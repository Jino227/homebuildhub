import { supabase } from './store.jsx'

export const STOREFRONT_IMAGE_BUCKET = 'storefront-images'

export function publicImageUrl(pathOrUrl) {
  if (!pathOrUrl) return ''
  if (/^https?:\/\//i.test(pathOrUrl) || pathOrUrl.startsWith('data:')) return pathOrUrl
  if (!supabase) return ''
  return supabase.storage.from(STOREFRONT_IMAGE_BUCKET).getPublicUrl(pathOrUrl).data.publicUrl
}
