import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: { host: "127.0.0.1", port: 5173, strictPort: true, open: true },
  define: { global: "globalThis" },
  optimizeDeps: { include: ["react", "react-dom"] },
  build: { rollupOptions: { output: { manualChunks: undefined } } },
  test: {
    environment: "jsdom",
    passWithNoTests: true,                           // test yoksa bile exit 0
    include: ["**/*.{test,spec}.?(c|m)[jt]s?(x)"],
    coverage: {
      provider: "v8",
      reporter: ["text", "lcov"],
      reportsDirectory: "coverage",
      exclude: [
        "node_modules/**",
        "**/dist/**",
        "**/coverage/**",
        "**/*.config.*",
        "frontend_backup_*/**"
      ]
    }
  }
});
