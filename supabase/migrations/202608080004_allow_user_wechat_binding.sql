grant select, insert, update on public.wechat_bindings to authenticated;
grant select, insert, update on public.wechat_subscriptions to authenticated;

create policy "Users manage own wechat binding"
on public.wechat_bindings for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users manage own wechat subscriptions"
on public.wechat_subscriptions for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
