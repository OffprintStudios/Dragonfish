import type { Actions, PageServerLoad } from "./$types";
import { fail, error, redirect } from "@sveltejs/kit";
import { BASE_URL } from "#lib/http";
import { SESSION_TOKEN_KEY } from "#lib/util/constants.ts";
import { z } from "zod";

const ProfileFormSchema = z.object({
    username: z.string().trim().refine((val) => val.length >= 3 && val.length <= 32, { error: "Usernames need to be between 3 and 32 characters long" }),
    links: z.array(z.httpUrl()),
});

type ProfileForm = Readonly<z.infer<typeof ProfileFormSchema>>;

export const load: PageServerLoad = async ({ cookies }) => {
    const token = cookies.get(SESSION_TOKEN_KEY);

    if (!token) {
        error(401, "Unauthorized");
    }
}

export const actions = {
    default: async ({ request, fetch, cookies }) => {
        const data = await request.formData();
        const rawInput = {
            username: data.get("username"),
            links: [] as string[],
        }
        
        const parsed = ProfileFormSchema.safeParse(rawInput);
        if (parsed.success !== true) {
			return fail(400, {
				values: {
					username: typeof rawInput.username === 'string' ? rawInput.username : '',
				},
				errors: z.flattenError(parsed.error).fieldErrors
			});
		}

        const payload: ProfileForm = parsed.data;
        const apiResponse = await fetch(`${BASE_URL}/accounts/profiles/create`, {
            method: "POST",
            body: JSON.stringify(payload),
            headers: {
                'Authorization': `Bearer ${cookies.get(SESSION_TOKEN_KEY)}`,
                "Content-Type": "application/json"
            }
        });

        if (apiResponse.ok !== true) {
            const apiError = await apiResponse.json();
            return fail(apiResponse.status, { message: apiError.reason });
        }

        return redirect(303, "/switch-profile");
    }
} satisfies Actions;