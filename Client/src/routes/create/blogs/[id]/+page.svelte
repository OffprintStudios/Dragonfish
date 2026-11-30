<script lang="ts">
    import { CreateNav } from "#lib/ui/nav";
    import { Popup, MarkdownHelp, Dropdown } from "#lib/ui/misc";
    import { IconDeviceFloppy, IconHelp, IconBookUpload, IconPencilStar, IconCalendarWeek, IconFileSettings, IconCircle, IconCircleCheck, IconMessages, IconExplicit } from "@tabler/icons-svelte";
    import { CrEditor } from "#lib/ui/forms";
	import { enhance } from "$app/forms";
    import type { PageProps } from "./$types";

    let { data }: PageProps = $props();
    let showMarkdownHints = $state(false);
</script>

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
                <form class="p-0!" method="POST" action="?/update" use:enhance>
                    <fieldset 
                        aria-label="Visibility"
                        class="flex items-center justify-between w-full p-0! bg-cr-select! rounded-lg! overflow-hidden opacity-50 transition-opacity not-disabled:opacity-100" 
                        disabled={!data.blog.publishedOn}
                    >
                        <button 
                            type="submit" 
                            name="visibility"
                            value="Public"
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={data.blog.visibility === 'Public'}
                            class:text-white={data.blog.visibility === 'Public'}
                            aria-pressed={data.blog.visibility === 'Public'}
                            onclick={() => data.blog.visibility = 'Public'}
                            disabled={!data.blog.publishedOn}
                        >
                            Public
                        </button>
                        <button 
                            type="submit" 
                            name="visibility"
                            value="Profile"
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={data.blog.visibility === 'Profile'}
                            class:text-white={data.blog.visibility === 'Profile'}
                            aria-pressed={data.blog.visibility === 'Profile'}
                            onclick={() => data.blog.visibility = 'Profile'}
                            disabled={!data.blog.publishedOn}
                        >
                            Profile
                        </button>
                        <button 
                            type="submit"
                            name="visibility"
                            value="Private" 
                            class="text-sm all-small-caps font-semibold tracking-wide p-2 w-1/3 cursor-pointer disabled:cursor-not-allowed"
                            class:bg-cr-header={data.blog.visibility === 'Private'}
                            class:text-white={data.blog.visibility === 'Private'}
                            aria-pressed={data.blog.visibility === 'Private'}
                            onclick={() => data.blog.visibility = 'Private'}
                            disabled={!data.blog.publishedOn}
                        >
                            Private
                        </button>
                    </fieldset>
                </form>
                <hr class="w-full border-cr-header my-2" />
                <button class="dropdown-btn cr" type="button" onclick={() => data.blog.nsfw = !data.blog.nsfw}>
                    <span class="mr-2"><IconExplicit size="1.25rem" /></span>
                    <span class="flex-1">
                        {#if data.blog.nsfw}
                            Not Safe for Work
                        {:else}
                            Safe for Work
                        {/if}
                    </span>
                    <span>
                        {#if data.blog.nsfw}
                            <IconCircleCheck size="1.25rem" />
                        {:else}
                            <IconCircle size="1.25rem" />
                        {/if}
                    </span>
                </button>
                <button class="dropdown-btn cr" type="button" onclick={() => data.blog.allowComments = !data.blog.allowComments}>
                    <span class="mr-2"><IconMessages size="1.25rem" /></span>
                    <span class="flex-1">
                        {#if data.blog.allowComments}
                            Allow Comments
                        {:else}
                            No Comments
                        {/if}
                    </span>
                    <span>
                        {#if data.blog.allowComments}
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
        <h3 class="flex items-center text-xl font-bold tracking-tighter text-cr-header! relative top-0.5">Editing "{data.blog.title}"</h3>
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
        <button class="cr-button" type="submit" form="content-form">
            <span class="button-icon"><IconDeviceFloppy size="1.125rem" /></span>
            <span class="button-text">Save</span>
        </button>
        <span class="mx-1"></span>
        <Dropdown kind="create" primary={true} offset="0.75rem" ariaLabel="Publish Blog">
            {#snippet trigger()}
                <span class="button-icon"><IconBookUpload size="1.125rem" /></span>
                <span class="button-text">Publish</span>
            {/snippet}
            {#snippet content()}
                <button class="dropdown-btn cr" type="button">
                    <span class="mr-2"><IconPencilStar size="1.25rem" /></span>
                    <span>Publish Now</span>
                </button>
                <button class="dropdown-btn cr" type="button">
                    <span class="mr-2"><IconCalendarWeek size="1.25rem" /></span>
                    <span>Schedule Post</span>
                </button>
            {/snippet}
        </Dropdown>
    {/snippet}
</CreateNav>

<form id="content-form" method="POST" use:enhance={({ formData }) => {
    formData.set('nsfw', data.blog.nsfw ? 'true': 'false');
    formData.set('allowComments', data.blog.allowComments ? 'true' : 'false');
    formData.set('visibility', data.blog.visibility);
    formData.set('license', data.blog.license);
}}>
    <div class="flex flex-col w-full max-w-7xl min-h-[calc(100dvh-56px)] h-auto justify-start pt-12 pb-8 mx-auto">
        <textarea
            id="title"
            name="title"
            placeholder="A Day in the Life"
            maxlength="48"
            class="resize-none field-sizing-content box-border w-full text-center content-center h-24 text-5xl font-header text-cr-header placeholder:text-cr-placeholder placeholder:relative placeholder:top-0.5 border-0 bg-transparent focus:ring-0 focus:border-0"
            value={data.blog.title}
        ></textarea>
        <CrEditor
            name="body"
            placeholder="On a cool summer's day, in the lonesome quiet beneath the willow..."
            value={data.blog.body}
            defaultPreview={true}
        />
    </div>
</form>
