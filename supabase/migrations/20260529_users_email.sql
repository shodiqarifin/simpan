-- Add email column to users table (denormalized from auth.users for client-safe queries)
ALTER TABLE users ADD COLUMN IF NOT EXISTS email text;

-- Backfill existing users
UPDATE users u
SET email = (SELECT email FROM auth.users WHERE id = u.id);

-- Update create_school_user to also persist email
CREATE OR REPLACE FUNCTION create_school_user(
  p_email     text,
  p_password  text,
  p_full_name text,
  p_role      text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id   uuid;
  v_school_id uuid;
BEGIN
  IF (SELECT role FROM users WHERE id = auth.uid()) != 'admin' THEN
    RAISE EXCEPTION 'Akses ditolak.';
  END IF;

  SELECT school_id INTO v_school_id FROM users WHERE id = auth.uid();

  v_user_id := gen_random_uuid();
  INSERT INTO auth.users (
    id, instance_id, aud, role,
    email, encrypted_password,
    email_confirmed_at, created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data,
    is_super_admin,
    confirmation_token, recovery_token,
    email_change, email_change_token_new,
    email_change_token_current, reauthentication_token
  ) VALUES (
    v_user_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated',
    p_email,
    crypt(p_password, gen_salt('bf', 10)),
    now(), now(), now(),
    '{"provider":"email","providers":["email"]}',
    jsonb_build_object('full_name', p_full_name),
    false,
    '', '', '', '', '', ''
  );

  INSERT INTO users (id, school_id, full_name, role, email)
  VALUES (v_user_id, v_school_id, p_full_name, p_role, p_email);

  RETURN v_user_id;
END;
$$;
