alter table public.tasks
  add column if not exists task_kind text not null default 'normal',
  add column if not exists amount_total numeric(14,2) not null default 0,
  add column if not exists amount_received numeric(14,2) not null default 0;

alter table public.tasks add constraint tasks_task_kind_check check (task_kind in ('normal','money'));
alter table public.tasks add constraint tasks_amounts_check check (
  amount_total >= 0 and amount_received >= 0
  and (task_kind = 'normal' or amount_total > 0)
  and amount_received <= amount_total
);

create table public.task_payments (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  amount numeric(14,2) not null check (amount > 0),
  received_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index task_payments_user_received_idx on public.task_payments(user_id, received_at desc);
create index task_payments_task_idx on public.task_payments(task_id);
alter table public.task_payments enable row level security;
grant select, insert, delete on table public.task_payments to authenticated;

create policy "Users can read own payments" on public.task_payments
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "Users can add own payments" on public.task_payments
  for insert to authenticated with check (
    (select auth.uid()) = user_id and exists (
      select 1 from public.tasks where tasks.id = task_payments.task_id
      and tasks.user_id = (select auth.uid()) and tasks.task_kind = 'money'
      and tasks.amount_received + task_payments.amount <= tasks.amount_total
    )
  );
create policy "Users can delete own payments" on public.task_payments
  for delete to authenticated using ((select auth.uid()) = user_id);

create or replace function public.apply_task_payment()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    update public.tasks set amount_received = amount_received + new.amount
      where id = new.task_id and user_id = new.user_id;
    return new;
  elsif tg_op = 'DELETE' then
    update public.tasks set amount_received = greatest(0, amount_received - old.amount)
      where id = old.task_id and user_id = old.user_id;
    return old;
  end if;
  return null;
end;
$$;

create trigger task_payments_apply_amount after insert or delete on public.task_payments
for each row execute function public.apply_task_payment();
grant select on table public.task_payments to service_role;
