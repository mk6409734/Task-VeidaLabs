import { z } from 'zod';

export const askJijiSchema = z.object({
  query: z.string()
    .min(3, 'Query must be at least 3 characters long')
    .max(500, 'Query must not exceed 500 characters')
    .trim(),
  user_id: z.string().uuid().optional(),
});

export type AskJijiInput = z.infer<typeof askJijiSchema>;
