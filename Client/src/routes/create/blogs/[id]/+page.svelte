<script lang="ts">
    import { CreateNav } from "#lib/ui/nav";
    import { Popup, MarkdownHelp, Dropdown } from "#lib/ui/misc";
    import { IconDeviceFloppy, IconHelp, IconBookUpload, IconFileSettings, IconCircle, IconCircleCheck, IconMessages, IconExplicit, IconLoader2, IconRocket, IconCalendarClock } from "@tabler/icons-svelte";
    import { CrEditor } from "#lib/ui/forms";
	import { enhance } from "$app/forms";
    import type { PageProps } from "./$types";
	import { untrack } from "svelte";

    let { data }: PageProps = $props();
    let showMarkdownHints = $state(false);

    let formEl: HTMLFormElement;
    let saving = $state(false);
    let publishMenuOpen = $state(false);

    const initial = untrack(() => data.blog);

    let nsfw = $state(initial.nsfw);
    let allowComments = $state(initial.allowComments);
    let visibility = $state(initial.visibility);

    let initialized = false;

    $effect(() => {
        // eslint-disable-next-line @typescript-eslint/no-unused-vars
        const _nsfw = nsfw;
        // eslint-disable-next-line @typescript-eslint/no-unused-vars
        const _allowComments = allowComments;
        // eslint-disable-next-line @typescript-eslint/no-unused-vars
        const _visibility = visibility;

        const shouldSkip = untrack(() => {
            if (!initialized) {
                initialized = true;
                return true;
            }
            return false;
        });

        if (shouldSkip || !formEl) return;

        untrack(() => formEl.requestSubmit());
    });
</script>

<form class="p-0!" method="POST" action="?/update" bind:this={formEl} use:enhance={({ formData }) => {
    saving = true;

    formData.set('nsfw', String(nsfw));
    formData.set('allowComments', String(allowComments));
    if (initial.publishedOn) {
        formData.set('visibility', initial.visibility);
    } else {
        formData.set('visibility', 'Private');
    }

    return async ({ update }) => {
        await update({ reset: false });
        saving = false;
    }
}}>
     <CreateNav
        showNav={false}
        returnURL="/create/blogs"
    >
        {#snippet leftTools()}
            <Dropdown kind="create" offset="0.75rem" ariaLabel="Blog Metadata">
                {#snippet trigger()}
                    <span class="button-icon"><IconFileSettings size="1.125rem" /></span>
                    <span class="button-text no-icon">Settings</span>
                {/snippet}
                {#snippet content()}
                    <fieldset 
                        aria-label="Visibility"
                        class="flex items-center justify-between w-full p-0! bg-cr-select! rounded-lg! overflow-hidden opacity-50 transition-opacity not-disabled:opacity-100"
                        disabled={!initial.publishedOn}
                    >
                        <button 
                            type="button"
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={visibility === 'Public'}
                            class:text-white={visibility === 'Public'}
                            aria-pressed={visibility === 'Public'}
                            onclick={() => visibility = 'Public'}
                            disabled={!initial.publishedOn}
                        >
                            Public
                        </button>
                        <button 
                            type="button"
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={visibility === 'Profile'}
                            class:text-white={visibility === 'Profile'}
                            aria-pressed={visibility === 'Profile'}
                            onclick={() => visibility = 'Profile'}
                            disabled={!initial.publishedOn}
                        >
                            Profile
                        </button>
                        <button 
                            type="submit"
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={visibility === 'Private'}
                            class:text-white={visibility === 'Private'}
                            aria-pressed={visibility === 'Private'}
                            onclick={() => visibility = 'Private'}
                            disabled={!initial.publishedOn}
                        >
                            Private
                        </button>
                    </fieldset>
                    <hr class="w-full border-cr-header my-2" />
                    <button class="dropdown-btn cr" type="button" onclick={() => nsfw = !nsfw}>
                        <span class="mr-2"><IconExplicit size="1.25rem" /></span>
                        <span class="flex-1">
                            {#if nsfw}
                                Not Safe for Work
                            {:else}
                                Safe for Work
                            {/if}
                        </span>
                        <span>
                            {#if nsfw}
                                <IconCircleCheck size="1.25rem" />
                            {:else}
                                <IconCircle size="1.25rem" />
                            {/if}
                        </span>
                    </button>
                    <button class="dropdown-btn cr" type="button" onclick={() => allowComments = !allowComments}>
                        <span class="mr-2"><IconMessages size="1.25rem" /></span>
                        <span class="flex-1">
                            {#if allowComments}
                                Allow Comments
                            {:else}
                                No Comments
                            {/if}
                        </span>
                        <span>
                            {#if allowComments}
                                <IconCircleCheck size="1.25rem" />
                            {:else}
                                <IconCircle size="1.25rem" />
                            {/if}
                        </span>
                    </button>
                {/snippet}
            </Dropdown>
        {/snippet}
        {#snippet header()}
            <h3 class="flex items-center text-xl font-bold tracking-tighter text-cr-header! relative top-0.5">Editing "{initial.title}"</h3>
        {/snippet}
        {#snippet tools()}
            <button
                type="button"
                class="flex items-center text-cr-header p-2 transition rounded-lg hover:bg-cr-hover cursor-pointer"
                onclick={() => showMarkdownHints = true}
            >
                <span><IconHelp size="1.25rem" /></span>
            </button>
            <Popup
                id="markdown-hints"
                bind:show={showMarkdownHints}
            >
                <MarkdownHelp />
            </Popup>
            <span class="mx-1"></span>
            <button class="cr-button disabled:cursor-not-allowed" type="submit" disabled={saving}>
                {#if saving}
                    <span class="button-icon"><IconLoader2 size="1.125rem" class="animate-spin" /></span>
                    <span class="button-text">Saving...</span>
                {:else}
                    <span class="button-icon"><IconDeviceFloppy size="1.125rem" /></span>
                    <span class="button-text">Save</span>
                {/if}
            </button>
            <span class="mx-1"></span>
            <button class="cr-button primary" type="button" onclick={() => publishMenuOpen = true }>
                <span class="button-icon"><IconBookUpload size="1.125rem" /></span>
                <span class="button-text">Publish</span>
            </button>
        {/snippet}
    </CreateNav>

    <div class="flex flex-col w-full max-w-7xl min-h-[calc(100dvh-56px)] h-auto justify-start pt-12 pb-8 mx-auto">
        <textarea
            id="title"
            name="title"
            placeholder="A Day in the Life"
            maxlength="48"
            class="resize-none field-sizing-content box-border w-full text-center content-center h-24 text-5xl font-header text-cr-header placeholder:text-cr-placeholder placeholder:relative placeholder:top-0.5 border-0 bg-transparent focus:ring-0 focus:border-0"
            value={initial.title}
        ></textarea>
        <CrEditor
            name="body"
            placeholder="On a cool summer's day, in the lonesome quiet beneath the willow..."
            value={initial.body}
            defaultPreview={true}
        />
    </div>
</form>

<Popup id="publish-menu" bind:show={publishMenuOpen}>
    <form class="flex flex-col p-8" method="POST" action="?/publish" use:enhance>
        <h3 class="text-4xl text-center mb-2">Publish This Blog</h3>
        <span class="font-header text-center text-zinc-500 dark:text-zinc-400">For All The World To See</span>
        <span class="my-2"></span>
        <button
            type="button"
            class="flex items-center w-full"
        >
            <span><IconRocket /></span>
            <span>Publish Now</span>
        </button>
        <button
            type="button"
            class="flex items-center w-full"
        >
            <span><IconCalendarClock /></span>
            <span>Publish Later</span>
        </button>
    </form>
</Popup>
