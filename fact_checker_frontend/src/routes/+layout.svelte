<script lang="ts">
	import '../app.css';
	import Header from '$lib/components/Header.svelte';
	let { children } = $props();
</script>

<Header/>

<main class="container mx-auto p-4">
	{@render children()}
</main>

<footer class="text-center p-4 text-sm text-base-content/60">
  Fact Checker Frontend © {new Date().getFullYear()}
</footer>