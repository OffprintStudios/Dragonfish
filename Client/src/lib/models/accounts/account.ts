import { z } from "zod";
import { VALID_ROLES } from "./role";
import { isoDateField } from "../util/tools";

export const Account = z.object({
    id: z.uuid(),
    roles: z.array(z.enum(VALID_ROLES)),
    termsAgree: z.boolean().refine((val) => val === true, { error: "Must be true!" }),
    emailConfirmed: z.boolean().refine((val) => val === true, { error: "Must be true!" }),
    createdAt: isoDateField,
    updatedAt: isoDateField,
    token: z.jwt().nullish(),
});
