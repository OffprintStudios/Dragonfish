import { z } from "zod";
import { VALID_ROLES } from "./role";
import { isoDateField } from "../util/tools";

export const Profile = z.object({
    id: z.nanoid({ length: 10 }),
    roles: z.array(z.enum(VALID_ROLES)),
    username: z.string().min(3).max(32),
    avatar: z.httpUrl(),
    bannerArt: z.httpUrl().nullish(),
    bio: z.string().min(3).max(120),
    tagline: z.string().min(3).max(32),
    works: z.number(),
    blogs: z.number(),
    followers: z.number(),
    following: z.number(),
    links: z.array(z.httpUrl()),
    createdAt: isoDateField,
});
