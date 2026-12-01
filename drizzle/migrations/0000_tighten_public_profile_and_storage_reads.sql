DROP POLICY IF EXISTS "public read" ON public.ai_settings;
DROP POLICY IF EXISTS "profiles public read" ON public.profiles;
CREATE OR REPLACE VIEW public.profiles_public WITH (security_barrier = true) AS
  SELECT id, display_name, avatar_url
  FROM public.profiles;
GRANT SELECT ON public.profiles_public TO anon, authenticated;
DROP POLICY IF EXISTS "product_images public read" ON storage.objects;