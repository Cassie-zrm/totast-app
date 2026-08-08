create table if not exists public.wechat_bindings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  openid text not null unique,
  unionid text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.wechat_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  template_id text not null,
  status text not null check (status in ('accept', 'reject', 'ban')),
  available_count integer not null default 0 check (available_count >= 0),
  updated_at timestamptz not null default now(),
  unique (user_id, template_id)
);

alter table public.wechat_bindings enable row level security;
alter table public.wechat_subscriptions enable row level security;
revoke all on public.wechat_bindings from anon, authenticated;
revoke all on public.wechat_subscriptions from anon, authenticated;

create index if not exists wechat_subscriptions_send_idx
on public.wechat_subscriptions (user_id, template_id)
where status = 'accept' and available_count > 0;
