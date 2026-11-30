import { z } from "zod";
import { VALID_CONTENT_LICENSE, VALID_CONTENT_VISIBILITY } from "../tags";
import { paginateSchema } from "../util/tools";

const isoDateField = z.iso.datetime({ offset: true }).transform((val) => new Date(val));

export const Blog = z.object({
    id: z.nanoid({ length: 10 }),
    authorID: z.string(),
    authorName: z.string(),
    authorAvatar: z.httpUrl(),
    title: z.string().min(3).max(48),
    body: z.string().min(3),
    words: z.number(),
    views: z.number(),
    likes: z.number(),
    dislikes: z.number(),
    nsfw: z.boolean(),
    license: z.enum(VALID_CONTENT_LICENSE),
    visibility: z.enum(VALID_CONTENT_VISIBILITY),
    allowComments: z.boolean(),
    editedOn: isoDateField.nullish(),
    publishedOn: isoDateField.nullish(),
    createdAt: isoDateField,
    updatedAt: isoDateField,
});

export const PaginatedBlog = paginateSchema(Blog);
export type PaginatedBlogData = z.infer<typeof PaginatedBlog>;