# bind-wechat

此函数已部署到 Supabase。它验证当前 Supabase 用户、使用小程序临时 code 换取 openid，并保存用户绑定和订阅授权次数。

运行时需要在 Supabase Edge Function Secrets 配置 `WECHAT_APP_ID` 和 `WECHAT_APP_SECRET`。
