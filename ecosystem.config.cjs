// D:\danubex-dashboard\ecosystem.config.cjs
module.exports = {
  apps: [
    {
      name: "danubex-backend",
      cwd: "D:/danubex-dashboard/backend",
      script: "server.js",
      env: {
        PORT: "3002",
        HOST: "0.0.0.0"
      },
      watch: false,
      autorestart: true,
      max_memory_restart: "512M"
    },
    {
      name: "danubex-frontend",
      cwd: "D:/danubex-dashboard/frontend",
      script: "npm",
      args: "run dev",
      env: {
        VITE_API_URL: "http://127.0.0.1:3002"
      },
      watch: false,
      autorestart: true,
      max_memory_restart: "512M"
    }
  ]
};
