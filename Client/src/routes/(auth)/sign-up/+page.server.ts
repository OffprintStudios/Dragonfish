import type { Actions, PageServerLoad } from "./$types";
import { BASE_URL } from "#lib/http";
import { redirect, fail } from "@sveltejs/kit";
import { SESSION_TOKEN_KEY } from "#lib/util/constants.ts";
import { z } from "zod";
import { superValidate, message } from 'sveltekit-superforms';
import { zod4 } from 'sveltekit-superforms/adapters';

const RegisterForm = z.object({
    email: z.email({ error: "Somethin' ain't right..." }).trim(),
    password: z.string().trim().min(8, "Password must be at least 8 characters"),
    repeatPassword: z.string().trim().min(8, "Password must be at least 8 characters"),
    ageCheck: z.boolean().refine((val) => val === true, { error: "You must be 13 years of age or older" }),
    termsAgree: z.boolean().refine((val) => val === true, { error: "You must agree to the Terms of Service, Privacy Policy, and Offprint Constitution" }),
}).refine((data) => data.password === data.repeatPassword, {
    error: "Passwords do not match",
    path: ["repeatPassword"],
});

export const load: PageServerLoad = async ({ cookies }) => {
    const token = cookies.get(SESSION_TOKEN_KEY);
    const registerForm = await superValidate(zod4(RegisterForm));

    if (token) {
        return redirect(303, "/switch-profile");
    }

    return { registerForm };
}

export const actions = {
    default: async ({ request, fetch }) => {
        const registerForm = await superValidate(request, zod4(RegisterForm));
        if (registerForm.valid !== true) {
            return fail(400, { registerForm });
        }

        const payload = registerForm.data;
        const apiResponse = await fetch(`${BASE_URL}/auth/sign-up`, {
            method: "POST",
            body: JSON.stringify(payload),
            headers: {
                "Content-Type": "application/json"
            }
        });

        if (apiResponse.ok !== true) {
            const apiError = await apiResponse.json().catch(() => null);
            const reason = typeof apiError?.reason === 'string' && apiError.reason.length > 0 
                ? apiError.reason
                : 'Registration failed due to unknown server issue.';
        
            return message(registerForm, reason);
        }

        return redirect(303, "/confirm-email");
    }
} satisfies Actions;