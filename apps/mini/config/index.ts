import { defineConfig } from "@tarojs/cli";
import fs from "node:fs";
import path from "node:path";

function loadRootEnv() {
  const envPath = path.resolve(__dirname, "../../../.env.local");
  const result: Record<string, string> = {};
  if (!fs.existsSync(envPath)) return result;
  for (const line of fs.readFileSync(envPath, "utf8").split(/\r?\n/)) {
    const match = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$/);
    if (match) result[match[1]] = match[2].replace(/^['"]|['"]$/g, "");
  }
  return result;
}

const rootEnv = loadRootEnv();

export default defineConfig({
  projectName: "totast-mini",
  date: "2026-08-08",
  designWidth: 750,
  deviceRatio: { 750: 1 },
  sourceRoot: "src",
  outputRoot: process.env.TARO_OUTPUT_ROOT || "dist",
  framework: "react",
  compiler: "webpack5",
  cache: { enable: true },
  defineConstants: {
    SUPABASE_URL: JSON.stringify(rootEnv.NEXT_PUBLIC_SUPABASE_URL ?? ""),
    SUPABASE_ANON_KEY: JSON.stringify(rootEnv.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? ""),
  },
  mini: {
    postcss: {
      pxtransform: { enable: true },
      url: { enable: true, config: { limit: 1024 } },
      cssModules: { enable: false },
    },
  },
});
