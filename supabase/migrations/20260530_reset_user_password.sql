-- Admin dapat reset kata sandi user lain dalam sekolah yang sama
CREATE OR REPLACE FUNCTION reset_school_user_password(
  p_user_id uuid,
  p_password text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF (SELECT role FROM users WHERE id = auth.uid()) != 'admin' THEN
    RAISE EXCEPTION 'Akses ditolak.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM users
    WHERE id = p_user_id
    AND school_id = (SELECT school_id FROM users WHERE id = auth.uid())
  ) THEN
    RAISE EXCEPTION 'User tidak ditemukan.';
  END IF;

  UPDATE auth.users
  SET encrypted_password = crypt(p_password, gen_salt('bf', 10)),
      updated_at = now()
  WHERE id = p_user_id;
END;
$$;

GRANT EXECUTE ON FUNCTION reset_school_user_password TO authenticated;
