import { PROFILE_ID_KEY, SESSION_TOKEN_KEY } from "#lib/util/constants";
import type { PageServerLoad } from "./$types";
import { BASE_URL } from "#lib/http";
import { error } from "@sveltejs/kit";
import { PaginatedBlog } from "#lib/models/blogs";

export const load: PageServerLoad = async ({ fetch, cookies }) => {
    const token = cookies.get(SESSION_TOKEN_KEY);
    const profileID = cookies.get(PROFILE_ID_KEY);

    if (!token || !profileID) {
        throw error(401, "Unauthorized");
    }

    const apiResponse = await fetch(`${BASE_URL}/profiles/${profileID}/blogs/all`, {
        method: 'GET',
        headers: {
            "Authorization": `Bearer ${token}`,
        }
    });

    if (apiResponse.ok !== true) {
        throw error(apiResponse.status, apiResponse.statusText);
    }

    const rawData: unknown = await apiResponse.json();
    const parsed = PaginatedBlog.safeParse(rawData);

    if (parsed.success !== true) {
        const formattedIssues = parsed.error.issues.map((issue) => ({
	    	path: issue.path.join('.'),
	    	code: issue.code,
	    	message: issue.message
	    }));

	    console.error('PaginatedBlog validation failed:', JSON.stringify(formattedIssues, null, 2));
        throw error(502, 'Oops!');
    }

    return { blogs: parsed.data };
}