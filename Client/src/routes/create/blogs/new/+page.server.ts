import { BASE_URL } from '#lib/http';
import { PROFILE_ID_KEY, SESSION_TOKEN_KEY } from '#lib/util/constants.ts';
import type { Actions } from './$types';
import { fail, redirect } from '@sveltejs/kit';
import { z } from "zod";

const BlogCreateSchema = z.object({
    title: z.string().trim().min(3, 'Title must be at least 3 characters').max(48, 'Title must be 48 characters or fewer'),
	body: z.string().trim().min(3, 'Blog must be at least 3 characters')
});

type BlogCreate = Readonly<z.infer<typeof BlogCreateSchema>>;

export const actions = {
    default: async ({ request, fetch, cookies }) => {
        const data = await request.formData();
        const rawInput = {
            title: data.get('title'),
            body: data.get('body'),
        };

        const parsed = BlogCreateSchema.safeParse(rawInput);
        if (parsed.success !== true) {
			return fail(400, {
				values: {
					title: typeof rawInput.title === 'string' ? rawInput.title : '',
					body: typeof rawInput.body === 'string' ? rawInput.body : ''
				},
				errors: z.flattenError(parsed.error).fieldErrors
			});
		}

        const payload: BlogCreate = parsed.data;
        const apiResponse = await fetch(`${BASE_URL}/profiles/${cookies.get(PROFILE_ID_KEY)}/blogs/new`, {
            method: 'POST',
            body: JSON.stringify(payload),
            headers: {
                "Authorization": `Bearer ${cookies.get(SESSION_TOKEN_KEY)}`,
                "Content-Type": "application/json",
            },
        });

        if (apiResponse.ok) {
            return redirect(303, "/create/blogs");
        }
        
        const error = await apiResponse.json();
        return fail(apiResponse.status, { message: error.reason });
    }
} satisfies Actions;