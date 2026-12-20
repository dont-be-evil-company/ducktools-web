<script lang="ts">
	import HeadComponent from '$lib/HeadComponent.svelte';
	import CodeBlock from '$lib/CodeBlock.svelte';
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { redirect } from '@sveltejs/kit';
	const installSystems = [
		{
			name: 'install script (linux/macos)',
			value: 'unix'
		},
		{
			name: 'install script (windows)',
			value: 'windows'
		},
		{
			name: 'manual / source',
			value: 'manual'
		}
	];
	let installSystem = '';
	let form: HTMLFormElement;
	const onInstallSystemChange = () => {
		if (!browser) return;
		const formData = new FormData(form);
		const typeParam = formData.get('type');
		if (typeParam && typeof typeParam === 'string') {
			installSystem = typeParam;
			const url = new URL(window.location.href);
			url.searchParams.set('type', typeParam);
			window.history.replaceState({}, '', url.toString());
		}
	};
	onMount(() => {
		if (!browser) return;
		const urlParams = new URLSearchParams(window.location.search);
		const typeParam = urlParams.get('type');
		if (typeParam && !installSystems.some((system) => system.value === typeParam)) {
			redirect(302, '/install?type=unix');
		}
		if (typeParam) {
			installSystem = typeParam;
		} else {
			installSystem = 'unix';
		}
	});
</script>

<HeadComponent
	data={{
		title: 'Install · ducktools',
		description:
			'Install ducktools via install script on Linux, macOS, or Windows, or build from source.'
	}}
/>

<div id="install" class="hero bg-base-200 min-h-screen">
	<div class="hero-content w-full max-w-full min-w-0 text-center">
		<div class="w-full max-w-md min-w-0">
			<a href="/">
				<img src="/logo.png" alt="ducktools logo" class="m-5 mx-auto w-32" />
			</a>
			<h1 class="text-5xl font-bold">Install ⚡</h1>
			<p class="py-6">Install ducktools via ...</p>
			<form method="GET" bind:this={form}>
				<select name="type" oninput={onInstallSystemChange} class="select select-bordered mb-5">
					{#each installSystems as system}
						<option value={system.value} selected={installSystem === system.value}
							>{system.name}</option
						>
					{/each}
				</select>
			</form>
			<div class={installSystem === '' ? '' : 'hidden'}>
				<span class="loading loading-spinner text-info loading-xl"></span>
			</div>
			<div class={installSystem === 'unix' ? '' : 'hidden'}>
				<p class="mb-5">Linux / macOS:</p>
				<div class="text-left">
					<CodeBlock lang="sh" code={`curl -sSL https://ducktools.dev/install.sh | sh`} />
				</div>
				<p class="mt-5">
					Installs <code>ducktools</code>, <code>duckfmt</code>, <code>ducklint</code>, and
					<code>duckpkg</code>.
				</p>
			</div>
			<div class={installSystem === 'windows' ? '' : 'hidden'}>
				<p class="mb-5">Windows (PowerShell):</p>
				<div class="text-left">
					<CodeBlock lang="powershell" code={`iwr https://ducktools.dev/install.ps1 -useb | iex`} />
				</div>
			</div>
			<div class={installSystem === 'manual' ? '' : 'hidden'}>
				<p class="mb-5">
					Download a full or core archive from the
					<a class="text-secondary" href="/download">releases page</a>.
				</p>
				<p class="mb-5">Or build from source with Go 1.27 or newer:</p>
				<div class="text-left">
					<CodeBlock
						lang="sh"
						code={`task build
task install`}
					/>
				</div>
				<p class="mt-5 mb-5">Windows source build:</p>
				<div class="text-left">
					<CodeBlock
						lang="powershell"
						code={`go build -o dist/ducktools.exe ./cmd/ducktools
go build -o dist/duckfmt.exe ./cmd/duckfmt
go build -o dist/ducklint.exe ./cmd/ducklint
go build -o dist/duckpkg.exe ./cmd/duckpkg
go run ./scripts/install.go -mode full -src dist -dest $env:USERPROFILE\\bin`}
					/>
				</div>
			</div>
			<p>
				<a href="/"><button class="btn btn-primary mt-8">Back home</button></a>
			</p>
		</div>
	</div>
</div>
