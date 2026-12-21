import { mock } from './mock';
import { http } from './http';

export const isMock = import.meta.env.VITE_USE_MOCK !== 'false';
export const api = isMock ? mock : http;
