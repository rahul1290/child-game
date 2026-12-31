import { ApiEnvelope } from '@/types/api';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE_URL || 'http://127.0.0.1:8000/api/v1';

export const TOKEN_STORAGE_KEY = 'klp_auth_token';

export class ApiError extends Error {
  status: number;
  errors?: Record<string, string[]>;

  constructor(message: string, status: number, errors?: Record<string, string[]>) {
    super(message);
    this.status = status;
    this.errors = errors;
  }
}

let pendingRequests = 0;
const loadingListeners = new Set<(count: number) => void>();

function notifyLoading() {
  loadingListeners.forEach((fn) => fn(pendingRequests));
}

export function getPendingRequests(): number {
  return pendingRequests;
}

export function subscribeLoading(listener: (count: number) => void): () => void {
  loadingListeners.add(listener);
  listener(pendingRequests);
  return () => {
    loadingListeners.delete(listener);
  };
}

export function getAuthToken(): string | null {
  if (typeof window === 'undefined') return null;
  return window.localStorage.getItem(TOKEN_STORAGE_KEY);
}

export function setAuthToken(token: string | null) {
  if (typeof window === 'undefined') return;
  if (token) {
    window.localStorage.setItem(TOKEN_STORAGE_KEY, token);
  } else {
    window.localStorage.removeItem(TOKEN_STORAGE_KEY);
  }
}

export async function apiRequest<T>(
  path: string,
  options: RequestInit & { token?: string | null } = {}
): Promise<ApiEnvelope<T>> {
  const token = options.token !== undefined ? options.token : getAuthToken();
  const headers = new Headers(options.headers || {});

  if (!(options.body instanceof FormData)) {
    headers.set('Content-Type', 'application/json');
  }
  headers.set('Accept', 'application/json');
  if (token) {
    headers.set('Authorization', `Bearer ${token}`);
  }

  pendingRequests += 1;
  notifyLoading();

  try {
    const response = await fetch(`${API_BASE}${path}`, {
      ...options,
      headers,
    });

    const payload = await response.json().catch(() => ({
      success: false,
      message: `Request failed with status ${response.status}`,
    }));

    if (!response.ok || payload.success === false) {
      const firstValidationError = payload.errors
        ? Object.values(payload.errors as Record<string, string[]>)[0]?.[0]
        : undefined;
      throw new ApiError(
        firstValidationError || payload.message || 'API error',
        response.status,
        payload.errors
      );
    }

    return payload as ApiEnvelope<T>;
  } finally {
    pendingRequests = Math.max(0, pendingRequests - 1);
    notifyLoading();
  }
}

export function buildQuery(params: Record<string, string | number | boolean | undefined | null>): string {
  const sp = new URLSearchParams();
  Object.entries(params).forEach(([k, v]) => {
    if (v !== undefined && v !== null && v !== '') {
      sp.set(k, String(v));
    }
  });
  const str = sp.toString();
  return str ? `?${str}` : '';
}
