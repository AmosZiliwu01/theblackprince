ALTER TABLE public.giveaways
  ADD COLUMN IF NOT EXISTS image_url text,
  ADD COLUMN IF NOT EXISTS registration_starts_at timestamptz,
  ADD COLUMN IF NOT EXISTS giveaway_at timestamptz,
  ADD COLUMN IF NOT EXISTS requirements text;

CREATE TABLE public.giveaway_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  giveaway_id uuid NOT NULL REFERENCES public.giveaways(id) ON DELETE CASCADE,
  roblox_username text NOT NULL CHECK (roblox_username ~ '^[A-Za-z0-9_]{3,20}$'),
  roblox_username_key text NOT NULL CHECK (roblox_username_key ~ '^[a-z0-9_]{3,20}$'),
  tiktok_username text NOT NULL CHECK (tiktok_username ~ '^[A-Za-z0-9._]{2,24}$'),
  phone_number text NOT NULL CHECK (phone_number ~ '^\+?[0-9]{8,16}$'),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT giveaway_entries_once_per_username UNIQUE (giveaway_id, roblox_username_key)
);

CREATE INDEX giveaway_entries_giveaway_id_idx ON public.giveaway_entries (giveaway_id, created_at DESC);

GRANT SELECT ON public.giveaway_entries TO authenticated;
GRANT ALL ON public.giveaway_entries TO service_role;
ALTER TABLE public.giveaway_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins can read giveaway entries"
  ON public.giveaway_entries
  FOR SELECT
  TO authenticated
  USING (public.has_role(auth.uid(), 'admin'::public.app_role));

CREATE VIEW public.giveaway_entries_public WITH (security_barrier = true) AS
  SELECT e.giveaway_id, e.roblox_username, e.created_at
  FROM public.giveaway_entries AS e
  JOIN public.giveaways AS g ON g.id = e.giveaway_id
  WHERE g.active = true
    AND (g.ends_at IS NULL OR g.ends_at > now());
GRANT SELECT ON public.giveaway_entries_public TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.register_giveaway_entry(
  p_giveaway_id uuid,
  p_roblox_username text,
  p_tiktok_username text,
  p_phone_number text,
  p_confirmed_requirements boolean
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_registration_starts_at timestamptz;
  v_ends_at timestamptz;
  v_active boolean;
  v_roblox text;
  v_tiktok text;
  v_phone text;
  v_inserted integer;
BEGIN
  v_roblox := btrim(coalesce(p_roblox_username, ''));
  v_tiktok := regexp_replace(btrim(coalesce(p_tiktok_username, '')), '^@', '');
  v_phone := regexp_replace(btrim(coalesce(p_phone_number, '')), '[^0-9+]', '', 'g');

  IF p_confirmed_requirements IS DISTINCT FROM true THEN
    RETURN 'REQUIREMENTS_REQUIRED';
  END IF;
  IF p_giveaway_id IS NULL
     OR v_roblox !~ '^[A-Za-z0-9_]{3,20}$'
     OR v_tiktok !~ '^[A-Za-z0-9._]{2,24}$'
     OR v_phone !~ '^\+?[0-9]{8,16}$' THEN
    RETURN 'INVALID_ENTRY';
  END IF;

  SELECT active, registration_starts_at, ends_at
    INTO v_active, v_registration_starts_at, v_ends_at
    FROM public.giveaways
    WHERE id = p_giveaway_id
    FOR SHARE;

  IF NOT FOUND OR v_active IS DISTINCT FROM true
     OR (v_registration_starts_at IS NOT NULL AND v_registration_starts_at > now())
     OR (v_ends_at IS NOT NULL AND v_ends_at <= now()) THEN
    RETURN 'NOT_OPEN';
  END IF;

  INSERT INTO public.giveaway_entries (
    giveaway_id, roblox_username, roblox_username_key, tiktok_username, phone_number
  ) VALUES (
    p_giveaway_id, v_roblox, lower(v_roblox), v_tiktok, v_phone
  )
  ON CONFLICT (giveaway_id, roblox_username_key) DO NOTHING;

  GET DIAGNOSTICS v_inserted = ROW_COUNT;
  IF v_inserted = 0 THEN
    RETURN 'DUPLICATE_USERNAME';
  END IF;
  RETURN 'REGISTERED';
END;
$$;

REVOKE ALL ON FUNCTION public.register_giveaway_entry(uuid, text, text, text, boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.register_giveaway_entry(uuid, text, text, text, boolean) TO anon, authenticated, service_role;