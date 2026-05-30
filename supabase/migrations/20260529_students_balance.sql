-- Denormalize balance + last_transaction_date onto students
-- Eliminates full transaction scan on every student list page

alter table students
  add column if not exists balance              numeric(12,2) not null default 0,
  add column if not exists last_transaction_date date;

-- Backfill from existing transactions
update students s set
  balance = coalesce((
    select balance_after from transactions
    where student_id = s.id
    order by created_at desc limit 1
  ), 0),
  last_transaction_date = (
    select transaction_date from transactions
    where student_id = s.id
    order by created_at desc limit 1
  );

-- Replace record_transaction to keep students in sync
create or replace function record_transaction(
  p_student_id       uuid,
  p_type             text,
  p_amount           numeric,
  p_note             text    default null,
  p_transaction_date date    default current_date
) returns transactions language plpgsql security definer as $$
declare
  prev_balance numeric;
  new_balance  numeric;
  new_tx       transactions;
  v_school_id  uuid;
begin
  select school_id, balance
    into v_school_id, prev_balance
    from students
   where id = p_student_id;

  prev_balance := coalesce(prev_balance, 0);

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

  -- Keep denormalized columns in sync
  update students
     set balance               = new_balance,
         last_transaction_date = p_transaction_date
   where id = p_student_id;

  return new_tx;
end;
$$;

-- Update get_student_by_code to read balance from students (no subquery)
create or replace function get_student_by_code(p_code text)
returns table (
  id                    uuid,
  full_name             text,
  class_id              uuid,
  nis                   text,
  balance               numeric,
  txs                   json
) language sql security definer as $$
  select
    s.id,
    s.full_name,
    s.class_id,
    s.nis,
    s.balance,
    coalesce((
      select json_agg(t.* order by t.created_at desc)
        from transactions t
       where t.student_id = s.id
    ), '[]'::json) as txs
  from students s
  where s.access_code = upper(p_code);
$$;
