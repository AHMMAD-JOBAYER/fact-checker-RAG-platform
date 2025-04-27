<!-- src/routes/+page.svelte -->
<script lang="ts">
	import { PUBLIC_BACKEND_API_URL } from '$env/static/public';
  import axios from 'axios';
  import { onMount } from 'svelte';
  import { marked } from 'marked'; // Import marked

  // --- State Variables ---
  let selectedTab: 'text' | 'image' | 'article' = 'text';
  let textInput = '';
  let imageUrlInput = '';
  let articleUrlInput = '';
  let isLoading = false;
  let error: string | null = null;
  let result: CheckResponse | null = null;

  // --- Enums/Types (Match Backend) ---
  type VerdictType = 
  | "Supported"
  | "Contradicted"
  | "Insufficient Information"
  | "Mixed/Complex"
  | "Unknown";

  interface SearchResult {
    id: string;
    title: string;
    link: string;
    distance: number;
    document_snippet: string;
  }

  // Updated CheckResponse interface to match backend
  interface CheckResponse {
    query_type: string;
    query_content_preview: string;
    verdict: VerdictType; // Use the Enum/string from backend
    verdict_explanation: string; // Contains Markdown detail
    supporting_articles: SearchResult[];
  }

  // --- Functions ---
  async function handleSubmit() {
    isLoading = true;
    error = null;
    result = null;
    let requestBody: { [key: string]: string | undefined } = {};

    // Basic Frontend Validation
    let hasInput = false;
    if (selectedTab === 'text' && textInput.trim()) {
      requestBody = { text: textInput.trim() };
      hasInput = true;
    } else if (selectedTab === 'image' && imageUrlInput.trim()) {
      requestBody = { image_url: imageUrlInput.trim() };
      hasInput = true;
    } else if (selectedTab === 'article' && articleUrlInput.trim()) {
      requestBody = { article_url: articleUrlInput.trim() };
      hasInput = true;
    }

    if (!hasInput) {
      error = 'Please provide input in the selected tab.';
      isLoading = false;
      return;
    }

    // Validate URL format
    if ((selectedTab === 'image' || selectedTab === 'article') && !isValidHttpUrl(requestBody.image_url || requestBody.article_url || '')) {
        error = 'Please enter a valid HTTP or HTTPS URL.';
        isLoading = false;
        return;
    }


    try {
      const apiUrl = `${PUBLIC_BACKEND_API_URL}/check`;
      console.log('Sending request to:', apiUrl, 'with body:', requestBody);


      const response = await axios.post<CheckResponse>(apiUrl, requestBody, {
         timeout: 90000 // Increased timeout for potentially longer LLM calls (90s)
      });

      console.log('Received response:', response.data);
      // Ensure the verdict is treated as one of the enum values, default to UNKNOWN if not recognized
      if (!["Supported", "Contradicted", "Insufficient Information", "Mixed/Complex", "Unknown"].includes(response.data.verdict)) {
          console.warn(`Received unknown verdict type: ${response.data.verdict}. Defaulting to UNKNOWN.`);
          response.data.verdict = "Unknown";
      }
      result = response.data;

    } catch (err: any) {
      console.error('API Error:', err);
      if (axios.isAxiosError(err)) {
        if (err.response) {
          // Backend returned an error response (like 400, 422, 500)
          const detail = err.response.data?.detail;
          if (typeof detail === 'string') {
              error = `API Error (${err.response.status}): ${detail}`;
          } else if (Array.isArray(detail)) {
              // Handle Pydantic validation errors nicely
              error = `API Validation Error: ${detail.map((e: any) => `${e.loc?.join('.')} - ${e.msg}`).join('; ')}`;
          } else {
               error = `API Error: ${err.response.status} ${err.response.statusText || 'Received unexpected error format'}. Check backend logs.`;
               console.error("Raw error response data:", err.response.data); // Log raw data
          }
        } else if (err.request) {
          // Request made but no response (network error, timeout, CORS if backend not configured)
          error = 'Network Error: Could not reach the fact-checking service. Please ensure it is running and accessible.';
        } else {
          // Error setting up the request
          error = `Setup Error: ${err.message}`;
        }
      } else {
         // Non-Axios error
         error = `An unexpected error occurred: ${err.message || err}`;
      }
      result = null; // Ensure no stale results are shown
    } finally {
      isLoading = false;
    }
  }

  function isValidHttpUrl(string: string): boolean {
    if (!string) return false;
    try {
      const url = new URL(string);
      return url.protocol === "http:" || url.protocol === "https:";
    } catch (_) {
      return false;
    }
  }

  // Function to map VerdictType to DaisyUI alert class
  function getVerdictAlertClass(verdict: VerdictType): string {
      switch (verdict) {
          case "Supported":
              return 'alert-success';
          case "Contradicted":
              return 'alert-error';
          case "Mixed/Complex":
          case "Insufficient Information":
              return 'alert-warning';
          case "Unknown":
          default:
              return 'alert-info'; // Use info for unknown/fallback
      }
  }

    // Function to map VerdictType to a suitable icon SVG path data
    function getVerdictIconPath(verdict: VerdictType): string {
        switch (verdict) {
            case "Supported":
                return "M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"; // Check mark circle
            case "Contradicted":
                return "M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z"; // X mark circle
            case "Mixed/Complex":
            case "Insufficient Information":
                return "M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"; // Warning triangle
            case "Unknown":
            default:
                return "M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"; // Info circle
        }
    }


  // Configure marked (optional: for advanced settings like GFM breaks)
  marked.use({ gfm: true, breaks: true }); // Enable GitHub Flavored Markdown line breaks

</script>

<svelte:head>
    <title>Fact Checker</title>
     <!-- Include DaisyUI or Tailwind CSS -->
     <!-- Link to your CSS setup -->
</svelte:head>


<div class="container mx-auto p-4 max-w-4xl">
    <div class="prose max-w-none mb-6">
      <h1>Fact Check Content</h1>
      <p>Enter text, an image URL, or a news article URL below to check its veracity against collected news data using AI analysis.</p>
    </div>

    <!-- Input Form -->
    <div class="card bg-base-100 shadow-xl mb-6">
        <div class="card-body">
            <div role="tablist" class="tabs tabs-lifted tabs-lg">
            <button role="tab"
                    class="tab"
                    class:tab-active={selectedTab === 'text'}
                    on:click={() => selectedTab = 'text'}>
                Check Text
            </button>
            <button role="tab"
                    class="tab"
                    class:tab-active={selectedTab === 'image'}
                    on:click={() => selectedTab = 'image'}>
                Check Image URL
            </button>
            <button role="tab"
                    class="tab"
                    class:tab-active={selectedTab === 'article'}
                    on:click={() => selectedTab = 'article'}>
                Check Article URL
            </button>
            </div>

            <!-- Tab Content -->
            <div class="p-4 border border-base-300 rounded-b-box rounded-tr-box border-t-0 mt-[-1px] bg-base-100/30">
            {#if selectedTab === 'text'}
                <label for="text-input" class="label">
                <span class="label-text font-medium">Enter text claim:</span>
                </label>
                <textarea id="text-input"
                          bind:value={textInput}
                          class="textarea textarea-bordered w-full h-32 text-base"
                          placeholder="e.g., A study showed chocolate cures the common cold..."></textarea>
            {:else if selectedTab === 'image'}
                <label for="image-url-input" class="label">
                <span class="label-text font-medium">Enter image URL:</span>
                </label>
                <input id="image-url-input"
                       type="url"
                       bind:value={imageUrlInput}
                       class="input input-bordered w-full text-base"
                       placeholder="https://example.com/image.jpg">
            {:else if selectedTab === 'article'}
                <label for="article-url-input" class="label">
                <span class="label-text font-medium">Enter news article URL:</span>
                </label>
                <input id="article-url-input"
                       type="url"
                       bind:value={articleUrlInput}
                       class="input input-bordered w-full text-base"
                       placeholder="https://news.example.com/article/123">
            {/if}
            </div>

            <div class="card-actions justify-end mt-4">
            <button class="btn btn-primary btn-md" on:click={handleSubmit} disabled={isLoading}>
                {#if isLoading}
                <span class="loading loading-spinner loading-sm"></span> Checking...
                {:else}
                 <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-5 h-5 mr-1">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M21 21l-5.197-5.197m0 0A7.5 7.5 0 105.196 5.196a7.5 7.5 0 0010.607 10.607z" />
                  </svg>
                  Check Content
                {/if}
            </button>
            </div>
        </div>
    </div>

    <!-- Loading State -->
    {#if isLoading}
        <div class="text-center p-10">
            <span class="loading loading-dots loading-lg"></span>
            <p class="mt-4 text-lg">Analyzing content and searching news... <br> This might take up to a minute.</p>
        </div>
    {/if}

    <!-- Error Display -->
    {#if error}
        <div role="alert" class="alert alert-error shadow-lg mb-6">
            <svg xmlns="http://www.w3.org/2000/svg" class="stroke-current shrink-0 h-6 w-6" fill="none" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
            <div>
                <h3 class="font-bold">Error</h3>
                <div class="text-xs">{error}</div>
            </div>
        </div>
    {/if}

    <!-- Result Display -->
    {#if result && !isLoading}
        <div class="card bg-base-100 shadow-xl mb-6 transition-all duration-300 ease-in-out">
            <div class="card-body">
            <h2 class="card-title text-2xl">Fact Check Results</h2>

            <div class="divider divider-horizon before:bg-base-300 after:bg-base-300 text-sm font-medium">Query Details</div>
            <div class="grid grid-cols-1 md:grid-cols-[max-content,1fr] gap-x-4 gap-y-1 text-sm mb-4">
                <span class="font-semibold">Type:</span>
                <span class="badge badge-neutral badge-lg">{result.query_type}</span>
                <span class="font-semibold">Preview:</span>
                {#if result.query_type === 'image'}
                    <div class="mockup-code text-xs max-h-40 overflow-y-auto bg-base-200 col-span-1 md:col-span-2">
                        <pre data-prefix=">"><code>{result.query_content_preview}</code></pre>
                    </div>
                {:else}
                     <div class="mockup-code text-xs max-h-40 overflow-y-auto bg-base-200 col-span-1 md:col-span-2">
                         <pre data-prefix=">"><code>{result.query_content_preview}</code></pre>
                     </div>
                {/if}
            </div>


            <div class="divider divider-horizon before:bg-base-300 after:bg-base-300 text-sm font-medium">Verdict</div>
            <!-- Verdict Card with Dynamic Class and Icon -->
            <div role="alert" class="alert {getVerdictAlertClass(result.verdict)} shadow-lg mb-4">
                <svg xmlns="http://www.w3.org/2000/svg" class="stroke-current shrink-0 h-6 w-6" fill="none" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d={getVerdictIconPath(result.verdict)} />
                </svg>
                <div>
                    <h3 class="font-bold text-lg">{result.verdict}</h3>
                    <!-- Render Markdown Explanation -->
                    <div class="text-sm prose prose-sm max-w-none prose-headings:my-1 prose-p:my-1">
                        {@html marked.parse(result.verdict_explanation)}
                    </div>
                </div>
            </div>


            {#if result.supporting_articles && result.supporting_articles.length > 0}
                <div class="divider divider-horizon before:bg-base-300 after:bg-base-300 text-sm font-medium">Supporting Articles Found ({result.supporting_articles.length})</div>
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 mt-4">
                    {#each result.supporting_articles as article}
                    <div class="card card-compact bg-base-200 shadow-md hover:shadow-lg transition-shadow">
                        <div class="card-body">
                        <h3 class="card-title text-base leading-tight">{article.title}</h3>
                        <p class="text-xs opacity-60 italic">Similarity Distance: {article.distance.toFixed(4)}</p>
                        <p class="text-sm mt-2 line-clamp-3">"{article.document_snippet}"</p>
                        <div class="card-actions justify-end mt-2">
                            <a href={article.link} target="_blank" rel="noopener noreferrer" class="btn btn-xs btn-outline btn-primary">
                             Read More
                             <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-3 h-3 ml-1">
                                <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 6H5.25A2.25 2.25 0 003 8.25v10.5A2.25 2.25 0 005.25 21h10.5A2.25 2.25 0 0018 18.75V10.5m-10.5 6L21 3m0 0h-5.25M21 3v5.25" />
                              </svg>
                            </a>
                        </div>
                        </div>
                    </div>
                    {/each}
                </div>
            {:else}
                <div class="divider divider-horizon before:bg-base-300 after:bg-base-300 text-sm font-medium">Supporting Articles Found</div>
                <p class="text-center italic text-base-content/70 p-4 mt-2">No relevant supporting articles were found in the database for this query.</p>
            {/if}

            </div>
        </div>
    {/if}
</div>

<style>
  /*
    NOTE: Global Tailwind/DaisyUI styles (@tailwind base, components, utilities)
    should be in your main CSS file (e.g., src/app.css), not here.
    This block contains only component-specific overrides or styles
    not easily achievable with utility classes alone.
   */

  /* Style the prefix in DaisyUI's mockup-code component */
  /* We use custom CSS here to target the ::before pseudo-element specifically */
  /* and apply styles like opacity that aren't directly applicable via parent classes. */
  .mockup-code pre[data-prefix]::before {
    content: attr(data-prefix);
    display: inline-block; /* Keep default display */
    text-align: right; /* Keep default alignment */
    opacity: 0.5; /* Make prefix less prominent than main code */
    margin-right: 1rem; /* Standard spacing (equivalent to mr-4) */
  }

  /* --- Overrides for Tailwind Typography (`prose`) inside DaisyUI `alert` --- */
  /* The goal here is to make the rendered Markdown look good *within* the alert's styling */

  /* Ensure prose text color inherits from the alert for contrast/consistency */
  /* e.g., white text on error alert, dark text on warning alert */
   .alert :global(.prose) { /* Use :global() if needed, or rely on cascade if prose is direct child */
       color: inherit;
   }

  /* Adjust spacing for prose elements specifically within alerts for better density */
   .alert :global(.prose p), /* Target paragraphs */
   .alert :global(.prose ul), /* Target unordered lists */
   .alert :global(.prose ol) { /* Target ordered lists */
       margin-top: 0.5em;
       margin-bottom: 0.5em;
   }

   .alert :global(.prose h3) { /* Target h3 headings */
       margin-top: 0.8em;
       margin-bottom: 0.4em;
       /* font-size: 1.05em; */ /* Removed - often font-size adjustments are not needed */
       color: inherit; /* Ensure heading also inherits color */
   }

   /* Ensure links, bold text, and code blocks also inherit the alert's text color */
   .alert :global(.prose a) {
       color: inherit;
       text-decoration: underline; /* Keep underline for link clarity */
   }
    .alert :global(.prose strong) {
       color: inherit;
   }
    .alert :global(.prose code) {
       color: inherit;
        /* Apply a subtle background using rgba based on alert text color - tricky */
        /* Simpler: use a semi-transparent black/white overlay */
        background-color: rgba(0, 0, 0, 0.05); /* Subtle dark background */
        /* Consider adding contrast logic based on alert type if needed, but keep it simple */
        padding: 0.1em 0.3em;
        border-radius: 0.25em;
        font-size: 0.9em; /* Slightly smaller code font */
   }

    /* Example of conditional background for code based on light/dark mode (if using theme toggle) */
    /* html[data-theme="dark"] .alert :global(.prose code) {
        background-color: rgba(255, 255, 255, 0.1);
    } */

</style>