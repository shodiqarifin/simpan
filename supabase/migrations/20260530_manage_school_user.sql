-- Update nama dan email user dalam sekolah yang sama
CREATE OR REPLACE FUNCTION update_school_user(
  p_user_id  uuid,
  p_full_name text,
  p_email    text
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

  UPDATE users SET full_name = p_full_name, email = p_email WHERE id = p_user_id;
  UPDATE auth.users SET email = p_email, updated_at = now() WHERE id = p_user_id;
END;
$$;

-- Hapus user (hanya jika belum punya transaksi tercatat)
CREATE OR REPLACE FUNCTION delete_school_user(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_tx_count integer;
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

  IF p_user_id = auth.uid() THEN
    RAISE EXCEPTION 'Tidak dapat menghapus akun sendiri.';
  END IF;

  SELECT COUNT(*) INTO v_tx_count FROM transactions WHERE recorded_by = p_user_id;
  IF v_tx_count > 0 THEN
    RAISE EXCEPTION 'Guru ini memiliki % transaksi tercatat dan tidak dapat dihapus.', v_tx_count;
  END IF;

  DELETE FROM auth.users WHERE id = p_user_id;
END;
$$;

GRANT EXECUTE ON FUNCTION update_school_user TO authenticated;
GRANT EXECUTE ON FUNCTION delete_school_user TO authenticated;
