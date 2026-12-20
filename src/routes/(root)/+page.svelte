<script lang="ts">
	import '@fortawesome/fontawesome-free/css/all.css';
	import HeadComponent from '$lib/HeadComponent.svelte';

	const handleAnchorClick = (evt: Event) => {
		evt.preventDefault();
		const link = evt.currentTarget as HTMLAnchorElement;
		const anchorId = new URL(link.href).hash.replace('#', '');
		const anchor = document.getElementById(anchorId);
		window.scrollTo({
			top: anchor?.offsetTop,
			behavior: 'smooth'
		});
		window.history.pushState(null, '', `#${anchorId}`);
	};
</script>

<HeadComponent
	data={{
		title: 'ducktools',
		description:
			'Run the formatters and linters a repository already configured. duckfmt, ducklint, and duckpkg share one implementation.'
	}}
/>
<div id="start" class="hero bg-base-200 min-h-screen">
	<div class="hero-content w-full max-w-full min-w-0 text-center">
		<div class="w-full max-w-md min-w-0">
			<img src="/logo.png" alt="ducktools logo" class="m-5 mx-auto w-64" />
			<h1 class="text-5xl font-bold">ducktools</h1>
			<details>
				<summary>What does <span class="badge badge-warning">ducktools</span> do?</summary>
				<p>
					Ducktools runs the formatters and linters a repository already configured. It does not
					implement a new lint engine, and it does not download tools.
				</p>
				<p>
					The primary command is <code>ducktools</code>. The official wrappers are
					<code>duckfmt</code>, <code>ducklint</code>, and <code>duckpkg</code>.
				</p>
				<p class="mnemonic">
					<span class="badge badge-soft badge-warning">duckfmt</span>
					<span class="badge badge-soft badge-warning">ducklint</span>
					<span class="badge badge-soft badge-warning">duckpkg</span>
				</p>
			</details>
			<p class="py-6">
				Keep using Prettier, ESLint, Ruff, gofmt, and the other tools your project already pins.
				Ducktools finds the repository, selects those tools from native config, and starts each one
				with its working directory set to that repository root.
			</p>
			<p class="py-6">Ordinary projects need no <code>.ducktools.toml</code>.</p>
			<div class="flex flex-wrap justify-center gap-3">
				<a href="/install"><button class="btn btn-accent">Install</button></a>
				<a href="/docs"><button class="btn btn-info">Docs</button></a>
			</div>
		</div>
	</div>
</div>
<div id="get-involved" class="hero bg-base-200 min-h-screen">
	<div class="hero-content w-full max-w-full min-w-0 text-center">
		<div class="w-full max-w-md min-w-0">
			<a href="#get-involved" onclick={handleAnchorClick}>
				<h1 class="text-5xl font-bold">Get involved 📦</h1>
			</a>
			<p class="py-6">ducktools is open-source and we welcome contributions.</p>
			<p>
				View the
				<a class="text-secondary" href="https://github.com/dont-be-evil-company/ducktools">code</a>.
			</p>
		</div>
	</div>
</div>

<style>
	details {
		border-radius: 4px;
		padding: 10px;
		overflow: hidden;
	}

	summary {
		font-weight: bold;
		cursor: pointer;
		user-select: none;
		margin-bottom: 10px;
	}

	details::details-content {
		block-size: 0;
		opacity: 0;
		overflow: hidden;
		border: 5px solid transparent;
		background-color: #181818;
		transition:
			block-size 300ms ease,
			opacity 200ms ease,
			content-visibility 300ms allow-discrete;
	}

	details[open]::details-content {
		block-size: auto;
		opacity: 1;
		border: 5px solid #181818;
		border-radius: 10px;
	}

	details > summary:first-of-type {
		display: list-item;
		list-style: none;
	}

	details > summary:first-of-type:before {
		content: '📚';
		margin-right: 15px;
		display: inline-block;
	}

	details[open] > summary:first-of-type:before {
		content: '📖';
	}

	details p {
		margin: 10px 20px auto 20px;
		font-size: 16px;
	}

	details p.mnemonic {
		font-size: 14px;
	}

	@supports (interpolate-size: allow-keywords) {
		:root {
			interpolate-size: allow-keywords;
		}
	}
</style>
