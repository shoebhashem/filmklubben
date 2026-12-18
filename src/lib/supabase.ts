import { createClient } from '@supabase/supabase-js'

// The film club lives in the `film` schema of the shared Supabase project
// (the same project as Sofiacirkel, whose tables are in `public`).
const DB_SCHEMA = 'film'

function getSupabaseUrl() {
  return process.env.NEXT_PUBLIC_SUPABASE_URL ?? ''
}
function getAnonKey() {
  return process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? ''
}

function createFilmClient(key: string, persistSession = true) {
  return createClient(getSupabaseUrl(), key, {
    db: { schema: DB_SCHEMA },
    auth: persistSession ? undefined : { autoRefreshToken: false, persistSession: false },
  })
}

export type FilmClient = ReturnType<typeof createFilmClient>

let _client: FilmClient | null = null

export function getSupabaseClient(): FilmClient {
  if (!_client) {
    _client = createFilmClient(getAnonKey())
  }
  return _client
}

export const supabase = new Proxy({} as FilmClient, {
  get(_target, prop) {
    return (getSupabaseClient() as unknown as Record<string | symbol, unknown>)[prop]
  },
})

export function getServiceClient(): FilmClient {
  return createFilmClient(process.env.SUPABASE_SERVICE_KEY ?? '', false)
}
