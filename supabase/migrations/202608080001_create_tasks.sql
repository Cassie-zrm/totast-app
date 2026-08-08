create extension if not exists pgcrypto;

create type public.task_repeat_rule as enum ('none', 'daily');

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  notes text,
  due_at timestamptz,
  remind_at timestamptz,
  repeat_rule public.task_repeat_rule not null default 'none',
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index tasks_user_due_idx on public.tasks (user_id, due_at);
create index tasks_pending_reminders_idx on public.tasks (remind_at) where completed_at is null;

alter table public.tasks enable row level security;

grant select, insert, update, delete on table public.tasks to authenticated;

create policy "Users can read their own tasks" on public.tasks for select using ((select auth.uid()) = user_id);
create policy "Users can create their own tasks" on public.tasks for insert with check ((select auth.uid()) = user_id);
create policy "Users can update their own tasks" on public.tasks for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Users can delete their own tasks" on public.tasks for delete using ((select auth.uid()) = user_id);

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger tasks_set_updated_at before update on public.tasks
for each row execute function public.set_updated_at();
