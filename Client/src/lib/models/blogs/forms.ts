import type { ContentLicense, ContentVisibility } from "../tags";

export interface BlogCreate {
    readonly title: string;
    readonly body: string;
}

export interface BlogUpdate {
    readonly title: string | null;
    readonly body: string | null;
    readonly nsfw: boolean | null;
    readonly license: ContentLicense | null;
    readonly visibility: ContentVisibility | null;
}