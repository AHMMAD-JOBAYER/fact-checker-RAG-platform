from enum import Enum
import os
import logging
from io import BytesIO
from dotenv import load_dotenv
import httpx
import google.generativeai as genai
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field, HttpUrl, model_validator
from typing import Optional, List, Any
from bs4 import BeautifulSoup
from PIL import Image, UnidentifiedImageError

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
NEWS_COLLECTOR_API_URL = os.getenv("NEWS_COLLECTOR_API_URL", "http://localhost:8000")
LLM_MODEL_NAME = "gemini-2.0-flash"
IMAGE_LLM_MODEL_NAME = "gemini-2.0-flash"

if not GEMINI_API_KEY:
    raise ValueError("GEMINI_API_KEY not found in environment variables.")
if not NEWS_COLLECTOR_API_URL:
    raise ValueError("NEWS_COLLECTOR_API_URL not found in environment variables.")

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s"
)

try:
    genai.configure(api_key=GEMINI_API_KEY)

    llm_model = genai.GenerativeModel(LLM_MODEL_NAME)
    image_model = genai.GenerativeModel(IMAGE_LLM_MODEL_NAME)
    logging.info(
        f"Gemini models ({LLM_MODEL_NAME}, {IMAGE_LLM_MODEL_NAME}) configured successfully."
    )
except Exception as e:
    logging.error(f"Failed to configure Gemini API or models: {e}")
    raise


class CheckRequest(BaseModel):
    text: Optional[str] = Field(None, description="Text content to check.")
    image_url: Optional[HttpUrl] = Field(None, description="URL of an image to check.")
    article_url: Optional[HttpUrl] = Field(
        None, description="URL of a news article to check."
    )

    @model_validator(mode="after")
    def check_at_least_one_field_provided(self) -> "CheckRequest":
        if not self.text and not self.image_url and not self.article_url:
            raise ValueError(
                "At least one of 'text', 'image_url', or 'article_url' must be provided."
            )

        if self.image_url:
            self.image_url = str(self.image_url)
        if self.article_url:
            self.article_url = str(self.article_url)
        return self


class SearchResult(BaseModel):
    id: str
    title: str
    link: str
    distance: float
    document_snippet: str


class VerdictType(str, Enum):
    SUPPORTED = "Supported"
    CONTRADICTED = "Contradicted"
    INSUFFICIENT = "Insufficient Information"
    MIXED = "Mixed/Complex"
    UNKNOWN = "Unknown"


class CheckResponse(BaseModel):
    query_type: str
    query_content_preview: str
    verdict: VerdictType
    verdict_explanation: str
    supporting_articles: List[SearchResult] = []


app = FastAPI(title="Fact Checker API", version="1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # or ["http://localhost:5173"] for SvelteKit dev server
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


async def fetch_url_content(url: str) -> str | None:
    """Fetches URL HTML and extracts text content (Simplified)."""
    try:
        async with httpx.AsyncClient() as client:
            headers = {
                "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
            }
            response = await client.get(
                url, timeout=30, headers=headers, follow_redirects=True
            )
            response.raise_for_status()

        soup = BeautifulSoup(response.content, "html.parser")

        for tag in soup(
            [
                "script",
                "style",
                "header",
                "footer",
                "nav",
                "aside",
                "form",
                "iframe",
                "img",
            ]
        ):
            tag.decompose()
        body = soup.find("body")
        article_text = ""
        if body:
            paragraphs = body.find_all("p")
            if paragraphs:
                article_text = "\n\n".join(
                    [
                        p.get_text(strip=True)
                        for p in paragraphs
                        if p.get_text(strip=True)
                    ]
                )
            if not article_text:
                article_text = body.get_text(separator="\n\n", strip=True)

        cleaned_text = " ".join(article_text.split())
        return cleaned_text if cleaned_text else None

    except httpx.RequestError as e:
        logging.error(f"HTTP error fetching URL content {url}: {e}")
        return None
    except Exception as e:
        logging.error(f"Error parsing URL content {url}: {e}")
        return None


async def fetch_image_data(url: str) -> Image.Image | None:
    """Fetches image data from a URL."""
    try:
        async with httpx.AsyncClient() as client:
            headers = {
                "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
            }

            response = await client.get(
                url, timeout=30, headers=headers, follow_redirects=True
            )
            response.raise_for_status()

            content_type = response.headers.get("content-type", "").lower()
            if not content_type.startswith("image/"):
                logging.error(
                    f"URL {url} did not return an image. Content-Type: {content_type}"
                )
                return None

            image = Image.open(BytesIO(response.content))
            return image
    except httpx.RequestError as e:
        logging.error(f"HTTP error fetching image {url}: {e}")
        return None

    except UnidentifiedImageError:
        logging.error(
            f"Could not identify image file from {url}. The file may be corrupted or not a supported format."
        )
        return None
    except Exception as e:
        logging.error(f"Error processing image {url}: {e}")
        return None


async def get_image_description(image: Image.Image) -> str | None:
    """Uses Gemini to generate a textual description of an image."""
    try:
        prompt = "Describe this image factually and concisely, focusing on elements relevant to potential news events."
        response = await image_model.generate_content_async([prompt, image])

        if not response.candidates:
            logging.warning("Image description generation blocked or failed.")

            try:
                feedback = response.prompt_feedback
                logging.warning(f"Prompt Feedback: {feedback}")
            except Exception:
                pass
            return None

        description = response.text.strip()
        logging.info(f"Generated image description: {description[:100]}...")
        return description
    except Exception as e:
        logging.error(f"Error generating image description with Gemini: {e}")

        try:
            logging.error(f"Gemini response parts: {response.parts}")
        except Exception:
            pass
        return None


async def search_news_collector(
    query_text: str, n_results: int = 5
) -> List[SearchResult]:
    """Queries the News Collector API."""
    search_url = f"{NEWS_COLLECTOR_API_URL}/search"
    params = {"query_text": query_text, "n_results": n_results}
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(search_url, params=params, timeout=45)
            response.raise_for_status()
            data = response.json()

            results = [SearchResult(**item) for item in data.get("results", [])]
            logging.info(
                f"Found {len(results)} related articles for query: '{query_text[:50]}...'"
            )
            return results
    except httpx.RequestError as e:
        logging.error(f"HTTP error searching News Collector API at {search_url}: {e}")
        return []
    except Exception as e:
        logging.error(f"Error processing search results from News Collector API: {e}")
        return []


async def generate_verdict(
    original_input: Any, input_type: str, context_articles: List[SearchResult]
) -> (VerdictType, str):
    """Uses Gemini to generate a verdict based on input and context."""
    prompt_parts = []

    if input_type == "text":
        prompt_parts.append(f"Fact-check the following claim: '{original_input}'")
    elif input_type == "image":
        prompt_parts.append(
            "Analyze the claim or event potentially depicted in this image:"
        )
        prompt_parts.append(original_input)
    elif input_type == "article":
        prompt_parts.append(
            f"Analyze the main points or claims of the following article text: '{original_input[:2000]}...'"
        )

    if context_articles:
        prompt_parts.append(
            "\n\nConsider the following related news article snippets as context:"
        )
        for i, article in enumerate(context_articles):
            prompt_parts.append(
                f"\n--- Context Article {i + 1} ---\nTitle: {article.title}\nLink: {article.link}\nSnippet: {article.document_snippet}\n--- End Article {i + 1} ---"
            )
    else:
        prompt_parts.append(
            "\n\nNo directly related articles were found in the database for context."
        )

    prompt_parts.append(
        "\n\nBased ONLY on the provided input and the context articles (if any), provide a concise fact-checking verdict or analysis. "
        "State whether the claim/image/article appears supported, contradicted, or if there's insufficient information in the context. "
        "Be objective and avoid making definitive statements if the context is limited or conflicting. "
        "If analyzing an image, relate the context articles back to the image content if possible."
    )

    try:
        model_to_use = image_model if input_type == "image" else llm_model

        response = await model_to_use.generate_content_async(prompt_parts)

        if not response.candidates:
            logging.warning("Verdict generation failed or was blocked.")
            try:
                feedback = response.prompt_feedback
                logging.warning(f"Prompt Feedback: {feedback}")
                return "Verdict generation failed. The request may have been blocked due to safety settings or other issues."
            except Exception:
                return "Verdict generation failed due to an unknown issue or content blocking."

        verdict_explanation = response.text.strip()
        prompt_parts = [
            "This is a fact-checking verdict based on the following text:",
            verdict_explanation,
            "State one of the following for the verdict only, no other text:\n\n",
            ", ".join([', '.join(verdict.value for verdict in VerdictType)])
        ]
        response = await model_to_use.generate_content_async(prompt_parts)

        if not response.candidates:
            logging.warning("Verdict explanation generation failed or was blocked.")
            try:
                feedback = response.prompt_feedback
                logging.warning(f"Prompt Feedback: {feedback}")
                return "Verdict explanation generation failed. The request may have been blocked due to safety settings or other issues."
            except Exception:
                return "Verdict explanation generation failed due to an unknown issue or content blocking."

        verdict = response.text.strip()
        logging.info("Generated verdict successfully.")
        return verdict, verdict_explanation
    except Exception as e:
        logging.error(f"Error generating verdict with Gemini: {e}")

        try:
            logging.error(f"Gemini response parts: {response.parts}")
        except Exception:
            pass
        return f"Error generating verdict: {e}"


@app.post("/check", response_model=CheckResponse)
async def check_content(request: CheckRequest):
    """
    Receives text, image URL, or article URL, finds related news,
    and returns a fact-checking verdict using Gemini.
    """
    query_text = None
    original_input_for_llm = None
    input_type = "unknown"
    query_content_preview = "N/A"

    if request.text:
        input_type = "text"
        query_text = request.text
        original_input_for_llm = request.text
        query_content_preview = request.text[:200] + (
            "..." if len(request.text) > 200 else ""
        )
        logging.info(f"Processing check request for text: {query_content_preview}")

    elif request.image_url:
        input_type = "image"
        logging.info(f"Processing check request for image URL: {request.image_url}")

        image = await fetch_image_data(request.image_url)
        if not image:
            raise HTTPException(
                status_code=400,
                detail=f"Could not fetch or process image from URL: {request.image_url}",
            )

        image_description = await get_image_description(image)
        if not image_description:
            logging.warning(
                f"Could not generate description for image {request.image_url}. Proceeding without text search query."
            )
            query_text = "Image analysis requested"
            query_content_preview = f"Image at {request.image_url} (description failed)"
        else:
            query_text = image_description
            query_content_preview = f"Image at {request.image_url} (Description: {image_description[:150]}...)"

        original_input_for_llm = image

    elif request.article_url:
        input_type = "article"
        logging.info(f"Processing check request for article URL: {request.article_url}")

        article_content = await fetch_url_content(request.article_url)
        if not article_content:
            raise HTTPException(
                status_code=400,
                detail=f"Could not fetch or parse content from article URL: {request.article_url}",
            )
        query_text = article_content
        original_input_for_llm = article_content
        query_content_preview = article_content[:200] + (
            "..." if len(article_content) > 200 else ""
        )
        logging.info(f"Fetched article content: {query_content_preview}")

    related_articles: List[SearchResult] = []
    if query_text and query_text != "Image analysis requested":
        related_articles = await search_news_collector(query_text)
    else:
        logging.info(
            "Skipping news collector search due to missing or placeholder query text."
        )

    verdict, verdict_explanation = await generate_verdict(
        original_input_for_llm, input_type, related_articles
    )

    return CheckResponse(
        query_type=input_type,
        query_content_preview=query_content_preview,
        verdict=verdict,
        verdict_explanation=verdict_explanation,
        supporting_articles=related_articles,
    )


@app.get("/")
async def read_root():
    return {"message": "Fact Checker API is running. Use the /check endpoint (POST)."}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8001, log_level="info")
