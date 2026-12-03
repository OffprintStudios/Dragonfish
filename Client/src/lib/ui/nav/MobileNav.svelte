<script lang="ts">
	import { resolve } from "$app/paths";
    import { page } from "$app/state";
    import { IconCompass, IconUsersGroup, IconLogin2, IconBooks, IconMailbox, IconWriting, IconCoffee, IconX, IconSwitch3, IconLink, IconSettings, IconChevronRight, IconLogout2 } from "@tabler/icons-svelte";
    import { AuthState } from "#lib/state/auth.svelte";
    import { cubicOut } from "svelte/easing";
    import { LinkBlock, RoleBadge } from "../misc";
    import { slugify } from "#lib/util/functions";
    import ashtreeLane from "#lib/assets/images/ashtree-lane.jpg";
    import { afterNavigate } from "$app/navigation";

    let auth = AuthState.useState();
    let showGuide = $state(false);

    function smoothOpen(node: HTMLDivElement, { duration = 240, y = 14 } = {}) {
        return {
            duration,
            easing: cubicOut,
            css: (t: number) => `
                opacity: ${t};
                transform: translate3d(0, ${(1 - t) * y}px, 0);
            `
        };
    }

    afterNavigate(() => {
        if (showGuide) {
            showGuide = false;
        }
    });
</script>

<div class="fixed md:hidden w-full bottom-0 z-100 text-black dark:text-white">
    {#if auth.currProfile && showGuide}
        {@const profile = auth.currProfile}
        <div
            class="overflow-hidden rounded-t-4xl w-11/12 mx-auto bg-zinc-200/50 dark:bg-zinc-700/50 backdrop-blur-lg z-50 border border-b-0 default-shadow border-white/25"
            transition:smoothOpen={{ duration: 240, y: 14 }}
        >
            <div class="flex flex-col items-center justify-center w-full pb-4">
                <div class="h-16 w-full">
                    {#if profile.bannerArt}
                        <img src={profile.bannerArt} class="w-full h-16 object-cover" alt={profile.username} />
                    {:else}
                        <div class="w-full h-28 bg-linear-to-b from-accent to-transparent"></div>
                    {/if}
                </div>
                <div class="flex items-center w-full px-4">
                    <img src={profile.avatar} class="block w-20 h-20 object-cover rounded-full mr-2" alt={profile.username} />
                    <div>
                        <a href={resolve("/(base)/profile/[id]/[[username]]", { id: profile.id, username: slugify(profile.username) })}><h3 class="text-3xl relative top-1.5 mb-4">{profile.username}</h3></a>
                        <RoleBadge allRoles={['User']} />
                    </div>
                </div>
                <div class="flex items-center w-full px-4 pt-4">
                    <LinkBlock
                        id="view-works"
                        title="View Works"
                        href="/create/works"
                        primary
                        fullWidth
                    >
                        <span class="button-icon"><IconWriting /></span>
                        <span class="button-text">View Works</span>
                    </LinkBlock>
                    <div class="mx-1"></div>
                    <LinkBlock
                        id="view-blogs"
                        title="View Blogs"
                        href="/create/blogs"
                        primary
                        fullWidth
                    >
                        <span class="button-icon"><IconCoffee /></span>
                        <span class="button-text">View Blogs</span>
                    </LinkBlock>
                </div>
            </div>
            <div class="flex flex-col w-full px-4">
                <div class="flex flex-col w-full rounded-xl bg-zinc-300/75 dark:bg-zinc-600/75 overflow-hidden">
                    <div class="flex items-center w-full px-2 pt-2 pb-3">
                        <img src={ashtreeLane} class="max-w-12.5 object-contain rounded-md mr-2" alt="story cover art" />
                        <div class="flex flex-col w-full">
                            <div class="flex items-center">
                                <span class="all-small-caps font-semibold tracking-wide text-sm">Continue Reading</span>
                                <span class="mx-1 relative">•</span>
                                <span class="text-xs text-zinc-500 dark:text-zinc-400 font-default relative top-[0.075rem]">3 chapters left</span>
                            </div>
                            <h6 class="text-lg relative -top-0.5 pt-1 pb-2">The Chronicles of Ashtree Lane</h6>
                            <span class="text-sm text-zinc-500 dark:text-zinc-400 relative -top-1.5 font-header">by Figments</span>
                            <progress id="reading-progress" value="73" max="100" class="w-full h-2 [&::-webkit-progress-bar]:rounded-lg [&::-webkit-progress-value]:rounded-lg [&::-webkit-progress-bar]:bg-zinc-500 dark:[&::-webkit-progress-bar]:bg-zinc-400 [&::-webkit-progress-value]:bg-accent [&::-moz-progress-bar]:bg-accent">73%</progress>
                        </div>
                    </div>
                </div>
                <div class="my-1"></div>
                <div class="flex flex-col w-full rounded-xl bg-zinc-300/75 dark:bg-zinc-600/75 overflow-hidden">
                    <a href={resolve("/(auth)/switch-profile")} class="flex items-center px-4 py-3 hover:bg-zinc-400/50 dark:hover:bg-zinc-500/50 transition">
                        <span class="mr-1"><IconSwitch3 size="1.25rem" /></span>
                        <span class="relative text-sm -top-px">Switch Profile</span>
                        <span class="flex-1"></span>
                        <span class="text-zinc-500 dark:text-zinc-400"><IconLink size="1.25rem" /></span>
                    </a>
                </div>
                <div class="my-1"></div>
                <div class="flex flex-col w-full rounded-xl bg-zinc-300/75 dark:bg-zinc-600/75 overflow-hidden">
                    <button
                        class="flex items-center px-4 py-2.5 border-b border-zinc-500/50 dark:border-zinc-400/50 hover:bg-zinc-400/50 dark:hover:bg-zinc-500/50 transition cursor-pointer"
                    >
                        <span class="mr-1"><IconSettings size="1.25rem" /></span>
                        <span class="relative text-sm -top-px">Settings</span>
                        <span class="flex-1"></span>
                        <span class="text-zinc-500 dark:text-zinc-400"><IconChevronRight size="1.25rem" /></span>
                    </button>
                    <button
                        class="flex items-center px-4 py-2.5 hover:bg-zinc-400/50 dark:hover:bg-zinc-500/50 transition cursor-pointer"
                    >
                        <span class="mr-1"><IconLogout2 size="1.25rem" /></span>
                        <span class="relative text-sm -top-px">Log Out</span>
                        <span class="flex-1"></span>
                        <span class="text-zinc-500 dark:text-zinc-400"><IconChevronRight size="1.25rem" /></span>
                    </button>
                </div>
                <div class="my-2"></div>
            </div>
        </div>
    {/if}
    <div
        class="flex items-center justify-between w-11/12 mx-auto mb-8 px-2 py-1.5 bg-zinc-200/50 dark:bg-zinc-700/50 backdrop-blur-lg z-50 border default-shadow border-white/25 {showGuide ? 'rounded-t-none rounded-b-4xl' : 'rounded-full'}"
    >
        <a
            class="flex flex-col items-center justify-center h-12.5 w-12.5 rounded-full transition hover:scale-110 [&[aria-current=page]]:bg-[whitesmoke] [&[aria-current=page]]:text-zinc-700 [&[aria-current=page]]:default-shadow [&[aria-current=page]]:hover:scale-100"
            href={resolve("/(base)")}
            aria-current={page.url.pathname === "/" ? 'page' : undefined}
        >
            <span class="relative"><IconCompass size="2rem" style="stroke-width: 1.5;" /></span>
        </a>
        <a
            class="flex flex-col items-center justify-center h-12.5 w-12.5 rounded-full transition hover:scale-110 [&[aria-current=page]]:bg-[whitesmoke] [&[aria-current=page]]:text-zinc-700 [&[aria-current=page]]:default-shadow [&[aria-current=page]]:hover:scale-100"
            href={resolve("/(base)/social")}
            aria-current={page.url.pathname.startsWith('/social') ? 'page' : undefined}
        >
            <span class="relative"><IconUsersGroup size="2rem" style="stroke-width: 1.5;" /></span>
        </a>
        {#if auth.currProfile}
            {#if showGuide}
                <button
                    type="button"
                    class="flex flex-col items-center justify-center h-10 w-10 rounded-full transition hover:scale-110 bg-[whitesmoke] text-zinc-700 default-shadow"
                    onclick={() => showGuide = false}
                >
                    <span class="relative"><IconX size="2rem" style="stroke-width: 1.5;" /></span>
                </button>
            {:else}
                <button type="button" onclick={() => showGuide = true}>
                    <div class="w-10 h-10 z-1 relative rounded-full border-2 border-zinc-400 dark:border-white overflow-hidden dark:bg-white bg-zinc-400">
                        <img src={auth.currProfile.avatar} class="w-full h-full object-cover" alt="avatar" />
                    </div>
                </button>
            {/if}
        {:else}
            <a
                class="flex flex-col items-center justify-center h-12.5 w-12.5 rounded-full transition hover:scale-110 [&[aria-current=page]]:bg-[whitesmoke] [&[aria-current=page]]:text-zinc-700 [&[aria-current=page]]:default-shadow [&[aria-current=page]]:hover:scale-100"
                href={resolve("/(auth)/log-in")}
                aria-current={page.url.pathname.startsWith('/log-in') ? 'page' : undefined}
            >
                <span class="relative"><IconLogin2 size="2rem" style="stroke-width: 1.5;" /></span>
            </a>
        {/if}
        <a
            class="flex flex-col items-center justify-center h-12.5 w-12.5 rounded-full transition hover:scale-110 [&[aria-current=page]]:bg-[whitesmoke] [&[aria-current=page]]:text-zinc-700 [&[aria-current=page]]:default-shadow [&[aria-current=page]]:hover:scale-100"
            href={resolve("/(base)/library")}
            aria-current={page.url.pathname.startsWith('/library') ? 'page' : undefined}
            aria-disabled={!auth.currProfile}
        >
            <span class="relative"><IconBooks size="2rem" style="stroke-width: 1.5;" /></span>
        </a>
        <a
            class="flex flex-col items-center justify-center h-12.5 w-12.5 rounded-full transition hover:scale-110 [&[aria-current=page]]:bg-[whitesmoke] [&[aria-current=page]]:text-zinc-700 [&[aria-current=page]]:default-shadow [&[aria-current=page]]:hover:scale-100"
            href={resolve("/(base)/activity/messages")}
            aria-current={page.url.pathname.startsWith('/activity') ? 'page' : undefined}
            aria-disabled={!auth.currProfile}
        >
            <span class="relative"><IconMailbox size="2rem" style="stroke-width: 1.5;" /></span>
        </a>
    </div>
</div>
