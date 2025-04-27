<!-- src/routes/+page.svelte -->
<script lang="ts">
	import { PUBLIC_BACKEND_API_URL } from '$env/static/public';
  import axios from 'axios';
  import { onMount } from 'svelte';

  // --- State Variables ---
  let selectedTab: 'text' | 'image' | 'article' = 'text';
  let textInput = '';
  let imageUrlInput = '';
  let articleUrlInput = '';
  let isLoading = false;
  let error: string | null = null;
  let result: CheckResponse | null = null;

  // --- Backend Response Type (mirror Pydantic model) ---
  interface SearchResult {
    id: string;
    title: string;
    link: string;
    distance: number;
    document_snippet: string;
  }

  interface CheckResponse {
    query_type: string;
    query_content_preview: string;
    verdict: string;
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

    // Validate URL format slightly (basic check)
    if ((selectedTab === 'image' || selectedTab === 'article') && !isValidHttpUrl(requestBody.image_url || requestBody.article_url || '')) {
        error = 'Please enter a valid HTTP or HTTPS URL.';
        isLoading = false;
        return;
    }


    try {
      const apiUrl = `${PUBLIC_BACKEND_API_URL}/check`;
      console.log('Sending request to:', apiUrl, 'with body:', requestBody);

      // TODO: Add Authorization header when auth is implemented
      // const headers = {
      //   'Content-Type': 'application/json',
      //   // 'Authorization': `Bearer ${your_auth_token}`
      // };

      const response = await axios.post<CheckResponse>(apiUrl, requestBody, {
         // headers: headers,
         timeout: 60000 // 60 second timeout for potentially long LLM calls
      });

      console.log('Received response:', response.data);
      result = response.data;

    } catch (err: any) {
      console.error('API Error:', err);
      if (axios.isAxiosError(err)) {
        if (err.response) {
          // Backend returned an error response (like 400, 422, 500)
          const detail = err.response.data?.detail;
          if (typeof detail === 'string') {
              error = `API Error: ${detail}`;
          } else if (Array.isArray(detail)) {
              // Handle Pydantic validation errors
              error = `API Error: ${detail.map((e: any) => `${e.loc?.join('.')} - ${e.msg}`).join(', ')}`;
          } else {
              error = `API Error: ${err.response.status} ${err.response.statusText || 'Unknown error'}`;
          }
        } else if (err.request) {
          // Request was made but no response received (network error, timeout)
          error = 'Network Error: Could not reach the fact-checking service. Is it running?';
        } else {
          // Something else happened setting up the request
          error = `Error: ${err.message}`;
        }
      } else {
         error = `An unexpected error occurred: ${err.message || err}`;
      }
      result = null; // Ensure no stale results are shown
    } finally {
      isLoading = false;
    }
  }

  function isValidHttpUrl(string: string) {
    let url;
    try {
        url = new URL(string);
    } catch (_) {
        return false;
    }
    return url.protocol === "http:" || url.protocol === "https:";
   }

  // --- Lifecycle ---
  // onMount(() => {
    // Could potentially load user state or themes here
  // });

</script>

<div class="prose max-w-none mb-6">
  <h1>Fact Check Content</h1>
  <p>Enter text, an image URL, or a news article URL below to check its veracity against collected news data.</p>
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
    <div class="p-4 border border-base-300 rounded-b-box rounded-tr-box border-t-0">
      {#if selectedTab === 'text'}
        <label for="text-input" class="label">
          <span class="label-text">Enter text claim:</span>
        </label>
        <textarea id="text-input"
                  bind:value={textInput}
                  class="textarea textarea-bordered w-full h-32"
                  placeholder="e.g., A study showed chocolate cures the common cold..."></textarea>
      {:else if selectedTab === 'image'}
        <label for="image-url-input" class="label">
          <span class="label-text">Enter image URL:</span>
        </label>
        <input id="image-url-input"
               type="url"
               bind:value={imageUrlInput}
               class="input input-bordered w-full"
               placeholder="https://example.com/image.jpg">
      {:else if selectedTab === 'article'}
        <label for="article-url-input" class="label">
          <span class="label-text">Enter news article URL:</span>
        </label>
        <input id="article-url-input"
               type="url"
               bind:value={articleUrlInput}
               class="input input-bordered w-full"
               placeholder="https://news.example.com/article/123">
      {/if}
    </div>

    <div class="card-actions justify-end mt-4">
      <button class="btn btn-primary" on:click={handleSubmit} disabled={isLoading}>
        {#if isLoading}
          <span class="loading loading-spinner loading-sm"></span> Checking...
        {:else}
          Check Content
        {/if}
      </button>
    </div>
  </div>
</div>

<!-- Loading State -->
{#if isLoading}
  <div class="text-center p-10">
    <span class="loading loading-lg loading-dots"></span>
    <p>Analyzing... this might take a moment.</p>
  </div>
{/if}

<!-- Error Display -->
{#if error}
  <div role="alert" class="alert alert-error shadow-lg mb-6">
    <svg xmlns="http://www.w3.org/2000/svg" class="stroke-current shrink-0 h-6 w-6" fill="none" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 14l2-2m0 0l2-2m-2 2l-2-2m2 2l2 2m7-2a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
    <span><strong>Error:</strong> {error}</span>
  </div>
{/if}

<!-- Result Display -->
{#if result && !isLoading}
  <div class="card bg-base-100 shadow-xl mb-6">
    <div class="card-body">
      <h2 class="card-title">Fact Check Results</h2>

      <div class="divider">Query Details</div>
      <p><strong>Type:</strong> <span class="badge badge-info">{result.query_type}</span></p>
      <p><strong>Preview:</strong></p>
      <div class="mockup-code text-sm max-h-40 overflow-y-auto">
          <pre data-prefix="$"><code>{result.query_content_preview}</code></pre>
      </div>

      <div class="divider">Verdict</div>
      <div class="alert alert-success shadow-lg"> <!-- Or alert-warning, alert-error based on verdict? Needs logic -->
         <!-- Icon could change based on verdict -->
        <svg xmlns="http://www.w3.org/2000/svg" class="stroke-current shrink-0 h-6 w-6" fill="none" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" /></svg>
        <p>{@html result.verdict.replace(/\n/g, '<br>')}</p> <!-- Use @html carefully, LLM output should be safe-ish -->
      </div>


      {#if result.supporting_articles && result.supporting_articles.length > 0}
         <div class="divider">Supporting Articles Found</div>
         <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            {#each result.supporting_articles as article}
              <div class="card card-compact bg-base-200 shadow">
                <div class="card-body">
                   <h3 class="card-title text-base">{article.title}</h3>
                   <p class="text-xs opacity-75">Similarity Distance: {article.distance.toFixed(4)}</p>
                   <p class="text-sm italic mt-2">"{article.document_snippet}"</p>
                   <div class="card-actions justify-end mt-2">
                     <a href={article.link} target="_blank" rel="noopener noreferrer" class="btn btn-xs btn-outline btn-primary">Read More</a>
                   </div>
                </div>
              </div>
            {/each}
         </div>
      {:else}
          <div class="divider">Supporting Articles Found</div>
          <p class="text-center italic text-base-content/70 p-4">No relevant supporting articles were found in the database for this query.</p>
      {/if}

    </div>
  </div>
{/if}

<style>
  /* Add any page-specific styles here if needed */
  .mockup-code {
     white-space: pre-wrap; /* Allow text wrapping in code block */
     word-break: break-word; /* Break long words */
  }
</style>