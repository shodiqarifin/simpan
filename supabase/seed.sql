-- SIMPAN — Demo Seed Data
-- Jalankan SETELAH semua migrations berhasil diapply.
-- Semua akun demo menggunakan password: demo1234

DO $$
DECLARE
  v_school_id uuid := '10000000-0000-0000-0000-000000000001';

  v_admin_id  uuid := '20000000-0000-0000-0000-000000000001';
  v_kepsek_id uuid := '20000000-0000-0000-0000-000000000002';
  v_guru1_id  uuid := '20000000-0000-0000-0000-000000000003';
  v_ortu_id   uuid := '20000000-0000-0000-0000-000000000004';

  v_class_5a  uuid := '30000000-0000-0000-0000-000000000001';
  v_class_6b  uuid := '30000000-0000-0000-0000-000000000002';

  -- Kelas 5A
  v_s1_id     uuid := '40000000-0000-0000-0000-000000000001'; -- Andi Pratama
  v_s2_id     uuid := '40000000-0000-0000-0000-000000000002'; -- Bintang Ramadhan
  v_s3_id     uuid := '40000000-0000-0000-0000-000000000003'; -- Citra Dewi
  v_s4_id     uuid := '40000000-0000-0000-0000-000000000004'; -- Dian Kusuma
  v_s5_id     uuid := '40000000-0000-0000-0000-000000000005'; -- Eka Santoso
  -- Kelas 6B
  v_s6_id     uuid := '40000000-0000-0000-0000-000000000006'; -- Fauzi Rahman
  v_s7_id     uuid := '40000000-0000-0000-0000-000000000007'; -- Gita Rahayu
  v_s8_id     uuid := '40000000-0000-0000-0000-000000000008'; -- Hendra Putra

  v_pw        text;
BEGIN
  -- Guard: skip jika sudah di-seed
  IF EXISTS (SELECT 1 FROM public.schools WHERE id = v_school_id) THEN
    RAISE NOTICE 'Seed data sudah ada, dilewati.';
    RETURN;
  END IF;

  v_pw := crypt('demo1234', gen_salt('bf', 10));

  -- ─── Auth users ───────────────────────────────────────────────
  INSERT INTO auth.users (
    id, instance_id, aud, role,
    email, encrypted_password,
    email_confirmed_at, created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data,
    is_super_admin,
    confirmation_token, recovery_token,
    email_change, email_change_token_new,
    email_change_token_current, reauthentication_token
  ) VALUES
    (v_admin_id,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'admin@simpan.demo',  v_pw, now(), now(), now(),
     '{"provider":"email","providers":["email"]}', '{"full_name":"Admin Sekolah"}',
     false, '', '', '', '', '', ''),
    (v_kepsek_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'kepsek@simpan.demo', v_pw, now(), now(), now(),
     '{"provider":"email","providers":["email"]}', '{"full_name":"Bu Siti Rahayu"}',
     false, '', '', '', '', '', ''),
    (v_guru1_id,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'guru1@simpan.demo',  v_pw, now(), now(), now(),
     '{"provider":"email","providers":["email"]}', '{"full_name":"Pak Budi Santoso"}',
     false, '', '', '', '', '', ''),
    (v_ortu_id,   '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'ortu@simpan.demo',   v_pw, now(), now(), now(),
     '{"provider":"email","providers":["email"]}', '{"full_name":"Ibu Dewi Pratama"}',
     false, '', '', '', '', '', '');

  -- ─── School ───────────────────────────────────────────────────
  INSERT INTO public.schools (id, name, address, founded_year)
  VALUES (v_school_id, 'SD Demo Simpan', 'Jl. Merdeka No. 1, Jakarta Pusat', '2010');

  -- ─── Users ────────────────────────────────────────────────────
  INSERT INTO public.users (id, school_id, full_name, role, email) VALUES
    (v_admin_id,  v_school_id, 'Admin Sekolah',    'admin',  'admin@simpan.demo'),
    (v_kepsek_id, v_school_id, 'Bu Siti Rahayu',   'kepsek', 'kepsek@simpan.demo'),
    (v_guru1_id,  v_school_id, 'Pak Budi Santoso', 'guru',   'guru1@simpan.demo'),
    (v_ortu_id,   v_school_id, 'Ibu Dewi Pratama', 'ortu',   'ortu@simpan.demo');

  -- ─── Classes ──────────────────────────────────────────────────
  INSERT INTO public.classes (id, school_id, name, grade, teacher_id) VALUES
    (v_class_5a, v_school_id, 'Kelas 5A', 5, v_guru1_id),
    (v_class_6b, v_school_id, 'Kelas 6B', 6, null);

  -- ─── Teacher ↔ Class ──────────────────────────────────────────
  INSERT INTO public.teacher_classes (user_id, class_id)
  VALUES (v_guru1_id, v_class_5a);

  -- ─── Students ─────────────────────────────────────────────────
  -- Kelas 5A (3 siswa punya kode akses yang ditampilkan di login demo)
  INSERT INTO public.students (id, school_id, class_id, full_name, nis, access_code) VALUES
    (v_s1_id, v_school_id, v_class_5a, 'Andi Pratama',     '20240001', '8HHTHH'),
    (v_s2_id, v_school_id, v_class_5a, 'Bintang Ramadhan', '20240002', 'GGJ4LB'),
    (v_s3_id, v_school_id, v_class_5a, 'Citra Dewi',       '20240003', '69NP6W'),
    (v_s4_id, v_school_id, v_class_5a, 'Dian Kusuma',      '20240004', NULL),
    (v_s5_id, v_school_id, v_class_5a, 'Eka Santoso',      '20240005', NULL);
  -- Kelas 6B
  INSERT INTO public.students (id, school_id, class_id, full_name, nis, access_code) VALUES
    (v_s6_id, v_school_id, v_class_6b, 'Fauzi Rahman', '20230001', NULL),
    (v_s7_id, v_school_id, v_class_6b, 'Gita Rahayu',  '20230002', NULL),
    (v_s8_id, v_school_id, v_class_6b, 'Hendra Putra', '20230003', NULL);

  -- ─── Parent ↔ Student ─────────────────────────────────────────
  INSERT INTO public.parent_students (user_id, student_id) VALUES
    (v_ortu_id, v_s1_id),
    (v_ortu_id, v_s2_id);

  -- ─── Transactions ─────────────────────────────────────────────
  -- Andi Pratama — saldo akhir: Rp 155.000
  INSERT INTO public.transactions (student_id, school_id, type, amount, balance_after, note, transaction_date, recorded_by) VALUES
    (v_s1_id, v_school_id, 'deposit',    50000, 50000,  'Setoran rutin',  '2026-01-15', v_guru1_id),
    (v_s1_id, v_school_id, 'deposit',    50000, 100000, 'Setoran rutin',  '2026-02-10', v_guru1_id),
    (v_s1_id, v_school_id, 'deposit',    25000, 125000, 'Setoran rutin',  '2026-03-05', v_guru1_id),
    (v_s1_id, v_school_id, 'withdrawal', 20000, 105000, 'Keperluan buku', '2026-03-20', v_guru1_id),
    (v_s1_id, v_school_id, 'deposit',    50000, 155000, 'Setoran rutin',  '2026-04-12', v_guru1_id);

  -- Bintang Ramadhan — saldo akhir: Rp 150.000
  INSERT INTO public.transactions (student_id, school_id, type, amount, balance_after, note, transaction_date, recorded_by) VALUES
    (v_s2_id, v_school_id, 'deposit', 75000,  75000,  'Setoran rutin', '2026-01-20', v_guru1_id),
    (v_s2_id, v_school_id, 'deposit', 50000,  125000, 'Setoran rutin', '2026-02-15', v_guru1_id),
    (v_s2_id, v_school_id, 'deposit', 25000,  150000, 'Setoran rutin', '2026-03-10', v_guru1_id);

  -- Citra Dewi — saldo akhir: Rp 70.000
  INSERT INTO public.transactions (student_id, school_id, type, amount, balance_after, note, transaction_date, recorded_by) VALUES
    (v_s3_id, v_school_id, 'deposit',    100000, 100000, 'Setoran perdana', '2026-01-10', v_guru1_id),
    (v_s3_id, v_school_id, 'withdrawal', 30000,  70000,  'Keperluan LKS',   '2026-03-15', v_guru1_id);

  -- Dian Kusuma — saldo akhir: Rp 75.000
  INSERT INTO public.transactions (student_id, school_id, type, amount, balance_after, note, transaction_date, recorded_by) VALUES
    (v_s4_id, v_school_id, 'deposit', 75000, 75000, 'Setoran rutin', '2026-02-01', v_guru1_id);

  -- Eka Santoso — saldo akhir: Rp 100.000
  INSERT INTO public.transactions (student_id, school_id, type, amount, balance_after, note, transaction_date, recorded_by) VALUES
    (v_s5_id, v_school_id, 'deposit', 50000,  50000,  'Setoran rutin', '2026-02-20', v_guru1_id),
    (v_s5_id, v_school_id, 'deposit', 50000,  100000, 'Setoran rutin', '2026-04-01', v_guru1_id);

  -- ─── Sync saldo denormalized ──────────────────────────────────
  UPDATE public.students SET balance = 155000, last_transaction_date = '2026-04-12' WHERE id = v_s1_id;
  UPDATE public.students SET balance = 150000, last_transaction_date = '2026-03-10' WHERE id = v_s2_id;
  UPDATE public.students SET balance =  70000, last_transaction_date = '2026-03-15' WHERE id = v_s3_id;
  UPDATE public.students SET balance =  75000, last_transaction_date = '2026-02-01' WHERE id = v_s4_id;
  UPDATE public.students SET balance = 100000, last_transaction_date = '2026-04-01' WHERE id = v_s5_id;

  RAISE NOTICE 'Seed selesai: 1 sekolah, 4 akun, 2 kelas, 8 siswa, 13 transaksi.';
END $$;
