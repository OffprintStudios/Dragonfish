import { BASE_URL } from "#lib/http";
import { Blog } from "#lib/models/blogs";
import { PROFILE_ID_KEY, SESSION_TOKEN_KEY } from "#lib/util/constants.ts";
import { error, fail } from "@sveltejs/kit";
import { z } from "zod";
import type { PageServerLoad, Actions } from "./$types";
import { VALID_CONTENT_LICENSE, VALID_CONTENT_VISIBILITY } from "#lib/models/tags/static.ts";
import { parseOptionalBoolean, parseOptionalString } from "#lib/util/functions";

const BlogUpdateSchema = z.object({
    title: z.string().trim().min(3, 'Title must be at least 3 characters').max(48, 'Title must be 48 characters or fewer').nullish(),
	body: z.string().trim().min(3, 'Blog must be at least 3 characters').nullish(),
    nsfw: z.boolean().nullish(),
    allowComments: z.boolean().nullish(),
    license: z.enum(VALID_CONTENT_LICENSE).nullish(),
    visibility: z.enum(VALID_CONTENT_VISIBILITY).nullish(),
});

export type BlogUpdate = {
	title?: string;
	body?: string;
	nsfw?: boolean;
	allowComments?: boolean;
	license?: z.infer<typeof BlogUpdateSchema>['license'] & {};
	visibility?: z.infer<typeof BlogUpdateSchema>['visibility'] & {};
};

function buildPatchPayload(data: z.infer<typeof BlogUpdateSchema>): BlogUpdate {
	const patch: BlogUpdate = {};

	if (data.title != null) patch.title = data.title;
	if (data.body != null) patch.body = data.body;
	if (data.nsfw != null) patch.nsfw = data.nsfw;
	if (data.allowComments != null) patch.allowComments = data.allowComments;
	if (data.license != null) patch.license = data.license;
	if (data.visibility != null) patch.visibility = data.visibility;

	return patch;
}

export const load: PageServerLoad = async ({ params, cookies, fetch }) => {
    const blogID = params.id;
    const sessionToken = cookies.get(SESSION_TOKEN_KEY);
    const profileID = cookies.get(PROFILE_ID_KEY);

    const apiResponse = await fetch(`${BASE_URL}/profiles/${profileID}/blogs/${blogID}/draft`, {
        method: 'GET',
        headers: {
            "Authorization": `Bearer ${sessionToken}`,
            "Content-Type": "application/json",
        }
    });

    if (apiResponse.ok !== true) {
        throw error(apiResponse.status, apiResponse.statusText);
    }

    const rawData: unknown = await apiResponse.json();
    const parsed = Blog.safeParse(rawData);

    if (parsed.success !== true) {
        console.error('Schema validation failed:', z.treeifyError(parsed.error));
		throw error(502, 'Invalid data received from upstream service');
    }

    return { blog: parsed.data };
}

export const actions = {
    update: async ({ request, cookies, params, fetch }) => {
        const data = await request.formData();

        const rawTitle = data.get('title');
		const rawBody = data.get('body');
		const rawNsfw = data.get('nsfw');
		const rawAllowComments = data.get('allowComments');
		const rawLicense = data.get('license');
		const rawVisibility = data.get('visibility');

		const rawInput = {
			title: parseOptionalString(rawTitle),
			body: parseOptionalString(rawBody),
			nsfw: parseOptionalBoolean(rawNsfw),
			allowComments: parseOptionalBoolean(rawAllowComments),
			license: parseOptionalString(rawLicense),
			visibility: parseOptionalString(rawVisibility)
		};

        const parsed = BlogUpdateSchema.safeParse(rawInput);
        const submittedValues = {
			title: typeof rawTitle === 'string' ? rawTitle : '',
			body: typeof rawBody === 'string' ? rawBody : '',
			nsfw: rawNsfw === 'true' || rawNsfw === 'on',
			allowComments: rawAllowComments === 'true' || rawAllowComments === 'on',
			license: typeof rawLicense === 'string' ? rawLicense : '',
			visibility: typeof rawVisibility === 'string' ? rawVisibility : ''
		};

        if (!parsed.success) {
			return fail(400, {
				values: submittedValues,
				errors: z.flattenError(parsed.error!).fieldErrors
			});
		}

        const patchPayload = buildPatchPayload(parsed.data);
        const apiResponse = await fetch(`${BASE_URL}/profiles/${cookies.get(PROFILE_ID_KEY)}/blogs/${params.id}/update`, {
            method: "PATCH",
            body: JSON.stringify(patchPayload),
            headers: {
                "Authorization": `Bearer ${cookies.get(SESSION_TOKEN_KEY)}`,
                "Content-Type": "application/json"
            }
        });

        if (apiResponse.ok !== true) {
            return fail(apiResponse.status, {
				values: submittedValues,
				formError: 'Update request rejected'
			});
        }

        return { success: true };
    },
    publish: async () => {}
} satisfies Actions;