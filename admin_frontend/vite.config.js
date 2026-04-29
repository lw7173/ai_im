import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
    server: {
      host: '0.0.0.0', // 监听所有网络接口，允许通过IP访问
      port: 5174, // 默认端口
      strictPort: false, // 如果端口被占用，自动尝试下一个可用端口
      open: false, // 启动时不自动打开浏览器
    },
})
