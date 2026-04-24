import type { ZodType } from 'zod'
import { NextResponse } from 'next/server'

export type ParseResult<T> = { data: T } | { error: NextResponse }

export async function parseJson<T>(
  req: Request,
  schema: ZodType<T>,
): Promise<ParseResult<T>> {
  const body = await req.json().catch(() => null)
  const result = schema.safeParse(body)
  if (!result.success) {
    return {
      error: NextResponse.json(
        { error: 'invalid_input', details: result.error.flatten() },
        { status: 400 },
      ),
    }
  }
  return { data: result.data }
}
