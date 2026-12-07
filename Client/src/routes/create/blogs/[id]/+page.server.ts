import { BASE_URL } from "#lib/http";
import { Blog } from "#lib/models/blogs";
import { PROFILE_ID_KEY, SESSION_TOKEN_KEY } from "#lib/util/constants.ts";
import { error, fail } from "@sveltejs/kit";
import { z } from "zod";
import type { PageServerLoad, Actions } from "./$types";
import { VALID_CONTENT_VISIBILITY } from "#lib/models/tags/static.ts";

const BlogUpdateSchema = z.object({
    title: z.string().trim().min(3, 'Title must be at least 3 characters').max(48, 'Title must be 48 characters or fewer'),
	body: z.string().trim().min(3, 'Blog must be at least 3 characters'),
    nsfw: z.preprocess((val) => {
        if (typeof val === 'boolean') return val;
        if (typeof val === 'string') {
            return val === 'on' || val === 'true' || val === '1';
        }
        return false;
    }, z.boolean()),
    allowComments: z.preprocess((val) => {
        if (typeof val === 'boolean') return val;
        if (typeof val === 'string') {
            return val === 'on' || val === 'true' || val === '1';
        }
        return false;
    }, z.boolean()),
    visibility: z.enum(VALID_CONTENT_VISIBILITY),
});

type BlogUpdate = Readonly<z.infer<typeof BlogUpdateSchema>>;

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
		const rawInput = {
			title: data.get("title"),
			body: data.get("body"),
			nsfw: data.get("nsfw"),
			allowComments: data.get("allow-comments"),
			visibility: data.get("visibility"),
		};

        const parsed = BlogUpdateSchema.safeParse(rawInput);
        const submittedValues = {
			title: typeof rawInput.title === 'string' ? rawInput.title : '',
			body: typeof rawInput.body === 'string' ? rawInput.body : '',
			nsfw: rawInput.nsfw === 'true' || rawInput.nsfw === 'on',
			allowComments: rawInput.allowComments === 'true' || rawInput.allowComments === 'on',
			visibility: typeof rawInput.visibility === 'string' ? rawInput.visibility : ''
		};

        if (!parsed.success) {
			return fail(400, {
				values: submittedValues,
				errors: z.flattenError(parsed.error!).fieldErrors
			});
		}

        const patchPayload: BlogUpdate = parsed.data;
        console.log(patchPayload);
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