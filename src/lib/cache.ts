import { purgeCache } from '@netlify/functions'

export const MOVIES_CACHE_TAG = 'movies'

export async function purgeMoviesCache(): Promise<void> {
  try {
    await purgeCache({ tags: [MOVIES_CACHE_TAG] })
  } catch (err) {
    // Outside Netlify (local dev) there is no CDN to purge; the write itself already succeeded
    console.warn('Could not purge movies cache', err)
  }
}
