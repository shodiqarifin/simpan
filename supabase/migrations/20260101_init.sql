-- SIMPAN — Initial Schema

-- Schools
create table schools (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  address     text,
  founded_year text,
  created_at  timestamptz default now()
);

-- Users (extends Supabase auth.users)
create table users (
  id          uuid primary key references auth.users(id) on delete cascade,
  school_id   uuid references schools(id) on delete cascade,
  full_name   text not null,
  role        text check (role in ('admin', 'kepsek', 'guru', 'ortu')) not null,
  created_at  timestamptz default now()
);

-- Classes
create table classes (
  id          uuid primary key default gen_random_uuid(),
  school_id   uuid references schools(id) on delete cascade not null,
  name        text not null,
  grade       integer not null,
  teacher_id  uuid references users(id) on delete set null,
  created_at  timestamptz default now()
);

-- Students
create table students (
  id           uuid primary key default gen_random_uuid(),
  school_id    uuid references schools(id) on delete cascade not null,
  class_id     uuid references classes(id) on delete set null,
  full_name    text not null,
  nis          text not null,
  access_code  text unique,
  created_at   timestamptz default now()
);

-- Teacher - Class (guru bisa pegang lebih dari 1 kelas)
create table teacher_classes (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references users(id) on delete cascade not null,
  class_id    uuid references classes(id) on delete cascade not null,
  unique (user_id, class_id)
);

-- Parent - Student
create table parent_students (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references users(id) on delete cascade,
  student_id  uuid references students(id) on delete cascade not null
);

-- Transactions
create table transactions (
  id               uuid primary key default gen_random_uuid(),
  student_id       uuid references students(id) on delete restrict not null,
  school_id        uuid references schools(id) on delete restrict not null,
  type             text check (type in ('deposit', 'withdrawal')) not null,
  amount           numeric(12,2) not null check (amount > 0),
  balance_after    numeric(12,2) not null check (balance_after >= 0),
  note             text,
  recorded_by      uuid references users(id) on delete restrict not null,
  transaction_date date not null,
  created_at       timestamptz default now()
);

-- Index for performance
create index transactions_student_id_idx on transactions (student_id, created_at desc);
create index transactions_school_id_idx on transactions (school_id, transaction_date desc);
create index students_school_class_idx on students (school_id, class_id);

-- Auto-generate access_code on student insert
create or replace function generate_access_code()
returns trigger language plpgsql as $$
declare
  chars text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  code  text;
  done  boolean := false;
begin
  while not done loop
    code := '';
    for i in 1..6 loop
      code := code || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    end loop;
    begin
      new.access_code := code;
      done := true;
    exception when unique_violation then
      done := false;
    end;
  end loop;
  return new;
end;
$$;

create trigger students_generate_code
  before insert on students
  for each row
  when (new.access_code is null)
  execute function generate_access_code();

-- Regenerate access_code function
create or replace function regenerate_access_code(p_student_id uuid)
returns text language plpgsql security definer as $$
declare
  chars text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  code  text;
  done  boolean := false;
begin
  while not done loop
    code := '';
    for i in 1..6 loop
      code := code || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    end loop;
    begin
      update students set access_code = code where id = p_student_id;
      done := true;
    exception when unique_violation then
      done := false;
    end;
  end loop;
  return code;
end;
$$;

-- Record transaction with atomic balance check
create or replace function record_transaction(
  p_student_id     uuid,
  p_type           text,
  p_amount         numeric,
  p_note           text default null,
  p_transaction_date date default current_date
) returns transactions language plpgsql security definer as $$
declare
  prev_balance numeric;
  new_balance  numeric;
  new_tx       transactions;
  v_school_id  uuid;
begin
  select school_id into v_school_id from students where id = p_student_id;

  select coalesce(
    (select balance_after from transactions
     where student_id = p_student_id
     order by created_at desc limit 1),
    0
  ) into prev_balance;

  if p_type = 'deposit' then
    new_balance := prev_balance + p_amount;
  elsif p_type = 'withdrawal' then
    new_balance := prev_balance - p_amount;
    if new_balance < 0 then
      raise exception 'Saldo tidak mencukupi. Saldo saat ini: Rp %.', prev_balance using errcode = 'P0001';
    end if;
  else
    raise exception 'Jenis transaksi tidak valid.';
  end if;

  insert into transactions (student_id, type, amount, balance_after, note, transaction_date, recorded_by, school_id)
  values (p_student_id, p_type, p_amount, new_balance, p_note, p_transaction_date, auth.uid(), v_school_id)
  returning * into new_tx;

  return new_tx;
end;
$$;

-- Public RPC: get student by access code (no auth needed)
create or replace function get_student_by_code(p_code text)
returns table (
  id           uuid,
  full_name    text,
  class_id     uuid,
  nis          text,
  balance      numeric,
  txs          json
) language sql security definer as $$
  select
    s.id,
    s.full_name,
    s.class_id,
    s.nis,
    coalesce((
      select balance_after from transactions
      where student_id = s.id
      order by created_at desc limit 1
    ), 0) as balance,
    coalesce((
      select json_agg(t.* order by t.created_at desc)
      from transactions t
      where t.student_id = s.id
    ), '[]'::json) as txs
  from students s
  where s.access_code = upper(p_code);
$$;

grant execute on function get_student_by_code to anon, authenticated;
grant execute on function regenerate_access_code to authenticated;
grant execute on function record_transaction to authenticated;

-- RLS
alter table schools enable row level security;
alter table users enable row level security;
alter table classes enable row level security;
alter table students enable row level security;
alter table teacher_classes enable row level security;
alter table parent_students enable row level security;
alter table transactions enable row level security;

-- Helper: get school_id of current user
create or replace function my_school_id()
returns uuid language sql security definer stable as $$
  select school_id from users where id = auth.uid()
$$;

create or replace function my_role()
returns text language sql security definer stable as $$
  select role from users where id = auth.uid()
$$;

-- Schools RLS
create policy "users can view own school" on schools
  for select using (id = my_school_id());

create policy "admin can update own school" on schools
  for update using (id = my_school_id() and my_role() = 'admin');

-- Users RLS
create policy "users can view users in own school" on users
  for select using (school_id = my_school_id());

-- Classes RLS
create policy "users can view classes in own school" on classes
  for select using (school_id = my_school_id());

create policy "admin can manage classes" on classes
  for all using (school_id = my_school_id() and my_role() = 'admin');

-- Students RLS
create policy "users can view students in own school" on students
  for select using (school_id = my_school_id());

create policy "admin can manage students" on students
  for all using (school_id = my_school_id() and my_role() = 'admin');

create policy "guru can manage students in their class" on students
  for all using (
    school_id = my_school_id() and my_role() = 'guru'
    and class_id in (select class_id from teacher_classes where user_id = auth.uid())
  );

-- Transactions RLS
create policy "users can view transactions in own school" on transactions
  for select using (school_id = my_school_id());

create policy "guru can insert transactions in their class" on transactions
  for insert with check (
    school_id = my_school_id()
    and recorded_by = auth.uid()
    and student_id in (
      select s.id from students s
      join teacher_classes tc on tc.class_id = s.class_id
      where tc.user_id = auth.uid()
    )
  );

-- Teacher classes RLS
create policy "users can view teacher_classes in own school" on teacher_classes
  for select using (
    user_id in (select id from users where school_id = my_school_id())
  );

create policy "admin can manage teacher_classes" on teacher_classes
  for all using (
    user_id in (select id from users where school_id = my_school_id())
    and my_role() = 'admin'
  );

-- Parent students RLS
create policy "ortu can view own parent_students" on parent_students
  for select using (user_id = auth.uid());

create policy "admin can manage parent_students" on parent_students
  for all using (my_role() = 'admin' or my_role() = 'guru');
