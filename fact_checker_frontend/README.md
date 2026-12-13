# Fact Checker Frontend

Web interface for the Fact-Checker RAG Platform built with **SvelteKit (Svelte 5)**, **TypeScript**, **TailwindCSS v4**, and **DaisyUI v5**.

## Features

- **Multi-Mode Claim Submission**: Tabbed interface supporting **Text**, **Image URL**, and **Article URL** verification.
- **Structured Verdict Display**: Color-coded verdict badges (`Supported`, `Contradicted`, `Insufficient Information`, `Mixed/Complex`, `Unknown`), Markdown-rendered LLM explanations (`marked`), and expandable supporting news article cards with source links and cosine distance scores.
- **Theme Switcher**: Built-in DaisyUI theme selector (`light`, `dark`, `cupcake`, `cyberpunk`, `synthwave`).

## Environment Variables

Copy `.env.example` to `.env`:

```env
PUBLIC_BACKEND_API_URL=http://localhost:8001
```

## Running Locally

```bash
# Install dependencies (Bun)
just install

# Start dev server (port 5173)
just dev

# Type-check, lint, and build
just check
just lint
just build
```
