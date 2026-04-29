import { create } from 'zustand';

const useAuthStore = create((set) => ({
  user: null,
  token: localStorage.getItem('user_token'),
  setAuth: (user, token) => {
    localStorage.setItem('user_token', token);
    set({ user, token });
  },
  logout: () => {
    localStorage.removeItem('user_token');
    set({ user: null, token: null });
  },
}));

export default useAuthStore;
