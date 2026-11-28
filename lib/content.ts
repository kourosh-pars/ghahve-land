import { createClient } from "@/lib/supabase/server";
import {
  CONTENT_DEFAULTS,
  type ContentKey,
  type ContentShapes,
} from "@/lib/content-defaults";

/**
 * Reads one editable page section from `public.site_content`, falling back to
 * the defaults shipped in code when nothing has been saved yet (or when the
 * backend is unavailable).
 */
export async function getContent<K extends ContentKey>(
  key: K,
): Promise<ContentShapes[K]> {
  const fallback = CONTENT_DEFAULTS[key];
  try {
    const supabase = await createClient();
    const { data, error } = await supabase
      .from("site_content")
      .select("data")
      .eq("key", key)
      .maybeSingle();
    if (error || !data?.data) return fallback;

    const stored = data.data as Partial<ContentShapes[K]>;
    return { ...fallback, ...stored };
  } catch (err) {
    console.error("[site_content]", err);
    return fallback;
  }
}
