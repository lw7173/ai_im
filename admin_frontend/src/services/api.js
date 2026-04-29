import axios from 'axios';

// 从环境变量读取 API 基础地址，如果没有配置则使用默认值
const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000/api',
});

// 请求拦截器：添加 token
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('admin_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// 响应拦截器：处理 401 未授权错误
api.interceptors.response.use(
  (response) => {
    // 请求成功，直接返回响应
    return response;
  },
  (error) => {
    // 请求失败，检查是否是 401 错误
    if (error.response && error.response.status === 401) {
      // 清除本地存储的 token
      localStorage.removeItem('admin_token');
      
      // 跳转到登录页面
      window.location.href = '/login';
    }
    
    // 返回错误，让调用方可以继续处理
    return Promise.reject(error);
  }
);

export default api;
