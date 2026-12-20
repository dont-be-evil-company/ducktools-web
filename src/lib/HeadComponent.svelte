<script lang="ts">
	import { page } from '$app/state';

	interface HeadData {
		title: string;
		description: string;
	}

	let { data }: { data: HeadData } = $props();

	const siteName = 'ducktools';
	const siteUrl = 'https://ducktools.dev';
	const imageUrl = `${siteUrl}/opengraph.png`;
	const imageAlt = 'Ducktools — format, lint, and upgrade packages, Docker, and CI.';

	const canonicalUrl = $derived(
		new URL(page.url.pathname, siteUrl).href
	);
</script>

<svelte:head>
	<!-- Basic SEO -->
	<title>{data.title}</title>
	<meta name="description" content={data.description} />
	<meta name="theme-color" content="#facc15" />
	<link rel="canonical" href={canonicalUrl} />

	<!-- Open Graph -->
	<meta property="og:type" content="website" />
	<meta property="og:locale" content="en_US" />
	<meta property="og:site_name" content={siteName} />
	<meta property="og:url" content={canonicalUrl} />
	<meta property="og:title" content={data.title} />
	<meta property="og:description" content={data.description} />

	<!-- Open Graph image -->
	<meta property="og:image" content={imageUrl} />
	<meta property="og:image:secure_url" content={imageUrl} />
	<meta property="og:image:type" content="image/png" />
	<meta property="og:image:width" content="1200" />
	<meta property="og:image:height" content="630" />
	<meta property="og:image:alt" content={imageAlt} />

	<!-- Twitter / X / Discord -->
	<meta name="twitter:card" content="summary_large_image" />
	<meta name="twitter:title" content={data.title} />
	<meta name="twitter:description" content={data.description} />
	<meta name="twitter:image" content={imageUrl} />
	<meta name="twitter:image:alt" content={imageAlt} />
</svelte:head>
