import { z } from "zod";

export interface Paginate<T> {
    items: T[];
    metadata: {
        page: number;
        per: number;
        total: number;
    };
}

export function paginateSchema<ItemSchema extends z.ZodType>(itemSchema: ItemSchema) {
    return z.object({
        items: z.array(itemSchema),
        metadata: z.object({
            page: z.number(),
            per: z.number(),
            total: z.number(),
        })
    });
}

export const isoDateField = z.iso.datetime({ offset: true }).transform((val) => new Date(val));