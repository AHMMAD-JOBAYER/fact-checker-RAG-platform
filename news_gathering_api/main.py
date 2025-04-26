import os
import logging
from dotenv import load_dotenv
import httpx
import feedparser
from bs4 import BeautifulSoup
import chromadb
import google.generativeai as genai
from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse
from fastapi_utils.tasks import repeat_every

from embeddings_tools import HuggingFaceEmbeddingFunction

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
RSS_FEED_URLS_STR = os.getenv("RSS_FEED_URLS")
CHROMADB_PATH = os.getenv("CHROMADB_PATH", "./chroma_db_data")
COLLECTION_NAME = os.getenv("COLLECTION_NAME", "news_articles")
FETCH_INTERVAL_SECONDS = int(os.getenv("FETCH_INTERVAL_SECONDS", 300))

if not GEMINI_API_KEY:
    raise ValueError("GEMINI_API_KEY not found in environment variables.")
if not RSS_FEED_URLS_STR:
    raise ValueError("RSS_FEED_URLS not found in environment variables.")
RSS_FEED_URLS = [url.strip() for url in RSS_FEED_URLS_STR.split(",") if url.strip()]
if not RSS_FEED_URLS:
    raise ValueError("No valid RSS_FEED_URLS found after parsing.")

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s"
)

try:
    genai.configure(api_key=GEMINI_API_KEY)
    logging.info("Gemini API configured successfully.")
except Exception as e:
    logging.error(f"Failed to configure Gemini API: {e}")
    logging.error("Please check your GEMINI_API_KEY and internet connection.")

    raise

try:
    client = chromadb.PersistentClient(path=CHROMADB_PATH)

    huggingface_embedding_function = HuggingFaceEmbeddingFunction(
        model_name="sentence-transformers/LaBSE"
    )

    collection = client.get_or_create_collection(
        name=COLLECTION_NAME, embedding_function=huggingface_embedding_function
    )
    logging.info(
        f"ChromaDB client initialized. Collection '{COLLECTION_NAME}' ready at '{CHROMADB_PATH}'."
    )
    logging.info(f"Current items in collection: {collection.count()}")
except Exception as e:
    logging.error(f"Failed to initialize ChromaDB or collection: {e}")

    raise

app = FastAPI(title="News Collector API", version="1.0")


async def fetch_article_text(url: str) -> str | None:
    """Fetches article HTML and extracts text content."""
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(url, timeout=30)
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

        article_text = ""
        body = soup.find("body")
        if body:
            paragraphs = body.find_all("p")
            if paragraphs:
                article_text = "\n\n".join([p.get_text() for p in paragraphs])
            else:
                article_text = body.get_text(separator="\n\n")

        article_text = " ".join(article_text.split())

        if not article_text:
            logging.warning(f"Could not extract significant text from {url}")
            return None

        return article_text

    except httpx.RequestError as e:
        logging.error(f"HTTP error fetching {url}: {e}")
        return None
    except Exception as e:
        logging.error(f"Error parsing article {url}: {e}")
        return None


async def process_rss_entry(entry):
    """Processes a single RSS entry, fetches article, and stores in ChromaDB."""
    link = entry.get("link")
    title = entry.get("title")

    doc_id = link or entry.get("guid")

    if not link or not title or not doc_id:
        logging.warning(
            f"Skipping entry due to missing link, title, or ID: {entry.get('title')}"
        )
        return

    try:
        existing = collection.get(ids=[doc_id], include=[])
        if existing and existing["ids"]:
            logging.info(f"Skipping '{title}': Already in ChromaDB.")
            return
    except Exception as e:
        logging.error(f"Error checking existence for {doc_id} in ChromaDB: {e}")

    logging.info(f"Processing: {title} ({link})")

    article_text = await fetch_article_text(link)

    if not article_text:
        logging.warning(f"Skipping '{title}': Could not fetch or parse article text.")
        return

    combined_text = f"Title: {title}\n\nArticle: {article_text}"

    try:
        collection.add(
            documents=[combined_text],
            ids=[doc_id],
            metadatas=[{"title": title, "link": link}],
        )
        logging.info(f"Successfully added '{title}' to ChromaDB.")
    except Exception as e:
        logging.error(f"Failed to add '{title}' ({doc_id}) to ChromaDB: {e}")


async def fetch_and_process_feeds():
    """Fetches all configured RSS feeds and processes new entries."""
    logging.info("Starting periodic news fetch.")
    for feed_url in RSS_FEED_URLS:
        try:
            logging.info(f"Fetching feed: {feed_url}")

            async with httpx.AsyncClient() as client:
                feed_response = await client.get(feed_url, timeout=30)
                feed_response.raise_for_status()
                feed_content = feed_response.content

            feed = feedparser.parse(feed_content)

            if feed.bozo:
                logging.warning(f"Error parsing feed {feed_url}: {feed.bozo_exception}")

            logging.info(f"Found {len(feed.entries)} entries in {feed_url}")

            for entry in feed.entries:
                await process_rss_entry(entry)

        except httpx.RequestError as e:
            logging.error(f"HTTP error fetching feed {feed_url}: {e}")
        except Exception as e:
            logging.error(f"Error processing feed {feed_url}: {e}")
    logging.info("Periodic news fetch finished.")


@app.on_event("startup")
@repeat_every(seconds=FETCH_INTERVAL_SECONDS)
async def periodic_news_fetch_task():
    """Repeats the news fetching and processing task."""
    await fetch_and_process_feeds()


@app.get("/")
async def read_root():
    return {"message": "News Collector API is running."}


@app.get("/status")
async def get_status():
    """Get the current status of the ChromaDB collection."""
    try:
        count = collection.count()
        return JSONResponse(
            content={"collection_name": COLLECTION_NAME, "item_count": count}
        )
    except Exception as e:
        logging.error(f"Error getting collection count: {e}")
        raise HTTPException(status_code=500, detail=f"Error accessing ChromaDB: {e}")


@app.post("/fetch_now")
async def trigger_fetch_now():
    """Manually trigger a news fetch and processing run."""
    logging.info("Manual fetch triggered.")

    await fetch_and_process_feeds()
    return JSONResponse(
        content={"message": "News fetch triggered. Check logs for progress."}
    )


@app.get("/search")
async def search_articles(query_text: str, n_results: int = 5):
    """Search the ChromaDB collection for articles similar to the query text."""
    if not query_text:
        raise HTTPException(status_code=400, detail="query_text parameter is required.")

    try:
        results = collection.query(
            query_texts=[query_text],
            n_results=n_results,
            include=[
                "metadatas",
                "documents",
                "distances",
            ],
        )

        formatted_results = []
        if results and results.get("ids") and results["ids"][0]:
            for i in range(len(results["ids"][0])):
                formatted_results.append(
                    {
                        "id": results["ids"][0][i],
                        "title": results["metadatas"][0][i].get("title", "N/A"),
                        "link": results["metadatas"][0][i].get("link", "N/A"),
                        "distance": results["distances"][0][i],
                        "document_snippet": results["documents"][0][i][:500] + "..."
                        if results["documents"][0][i]
                        else "No content preview",
                        "full_document_available": results["documents"][0][i]
                        is not None,
                    }
                )

        return JSONResponse(content={"query": query_text, "results": formatted_results})

    except Exception as e:
        logging.error(f"Error during search: {e}")
        raise HTTPException(
            status_code=500, detail=f"Error during search operation: {e}"
        )
