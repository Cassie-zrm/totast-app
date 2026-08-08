# Totast

基于 Next.js、Supabase、Tauri 的跨平台每日事项提醒应用。

## 本地启动

1. 将 `.env.example` 复制为 `.env.local` 并填写 Supabase 项目地址和公开密钥。
2. 在 Supabase SQL Editor 执行 `supabase/migrations/202608080001_create_tasks.sql`。
3. 运行 `npm install`，然后运行 `npm run dev`。

## 平台

- Web：Next.js 静态导出
- Desktop：Tauri 2，运行 `npm run desktop:dev`
- 微信小程序：见 `apps/mini/README.md`

## 安全

数据库已启用 RLS。前端只允许使用 publishable/anon key，绝不能放入 service role key。
