import type { Actions, PageServerLoad } from "./$types";
import { BASE_URL } from "#lib/http";
import { redirect, fail } from "@sveltejs/kit";
import { SESSION_TOKEN_KEY } from "#lib/util/constants.ts";
import { z } from "zod";

const RegisterFormSchema = z.object({
    email: z.email().trim(),
    password: z.string().trim().min(8, "Password must be at least 8 characters"),
    repeatPassword: z.string().trim().min(8, "Password must be at least 8 characters"),
    ageCheck: z.boolean().refine((val) => val === true, { error: "You must be 13 years of age or older" }),
    termsAgree: z.boolean().refine((val) => val === true, { error: "You must agree to the Terms of Service, Privacy Policy, and Offprint Constitution" }),
}).refine((data) => data.password === data.repeatPassword, {
    error: "Passwords do not match",
    path: ["repeatPassword"],
});

type RegisterForm = Readonly<z.infer<typeof RegisterFormSchema>>;

export const load: PageServerLoad = async ({ cookies }) => {
    const token = cookies.get(SESSION_TOKEN_KEY);

    if (token) {
        redirect(303, "/switch-profile");
    }
}

export const actions = {
    default: async ({ request, fetch }) => {
        const data = await request.formData();
        const rawInput = {
            email: data.get("email"),
            password: data.get("password"),
            repeatPassword: data.get("repeat-password"),
            ageCheck: data.get("age-check"),
            termsAgree: data.get("terms-agree")
        }

        const parsed = RegisterFormSchema.safeParse(rawInput);
        if (parsed.success !== true) {
			return fail(400, {
				values: {
					email: typeof rawInput.email === 'string' ? rawInput.email : '',
					password: typeof rawInput.password === 'string' ? rawInput.password : '',
                    repeatPassword: typeof rawInput.repeatPassword === 'string' ? rawInput.repeatPassword : '',
                    ageCheck: typeof rawInput.ageCheck === 'boolean' ? rawInput.ageCheck : '',
                    termsAgree: typeof rawInput.termsAgree === 'boolean' ? rawInput.termsAgree : '',
				},
				errors: z.flattenError(parsed.error).fieldErrors
			});
		}

        const payload: RegisterForm = parsed.data;
        const apiResponse = await fetch(`${BASE_URL}/auth/sign-up`, {
            method: "POST",
            body: JSON.stringify(payload),
            headers: {
                "Content-Type": "application/json"
            }
        });

        if (apiResponse.ok !== true) {
            const apiError = await apiResponse.json();
            return fail(apiResponse.status, { message: apiError.reason });
        }

        return redirect(303, "/confirm-email");
    }
} satisfies Actions;