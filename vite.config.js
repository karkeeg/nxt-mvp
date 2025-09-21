import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    host: '0.0.0.0', // Allow external connections (important for Docker)
    port: 5173,
    strictPort: true,
    watch: {
      usePolling: true, // Enable polling for Docker environments
    },
  },
  preview: {
    host: '0.0.0.0',
    port: 4173,
    strictPort: true,
  },
  build: {
    outDir: 'dist',
    sourcemap: false,
    rollupOptions: {
      output: {
        manualChunks: {
          vendor: ['react', 'react-dom'],
          router: ['react-router-dom'],
          ui: ['lucide-react', 'react-icons'],
          charts: ['chart.js', 'react-chartjs-2', 'recharts'],
          utils: ['date-fns', 'sweetalert2']
        }
      }
    }
  }
})