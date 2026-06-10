import axios, { AxiosError, AxiosInstance } from "axios";
import Constants from "expo-constants";
import { Platform } from "react-native";

/**
 * Resolve the API base URL.
 *
 * Order of precedence:
 *   1. EXPO_PUBLIC_API_BASE_URL env var (set in .env / EAS)
 *   2. app.json -> expo.extra.apiBaseUrl
 *   3. A sensible localhost default, adjusted per platform:
 *      - Android emulator can't reach the host via "localhost"; it uses 10.0.2.2.
 *      - A physical device needs your machine's LAN IP (derive from the Metro host).
 */
function resolveBaseUrl(): string {
  const fromEnv = process.env.EXPO_PUBLIC_API_BASE_URL;
  if (fromEnv) return fromEnv.replace(/\/$/, "");

  const fromExtra = (Constants.expoConfig?.extra as { apiBaseUrl?: string } | undefined)
    ?.apiBaseUrl;

  // Try to infer the dev machine host (works for physical devices on the same LAN).
  const hostUri =
    Constants.expoConfig?.hostUri ??
    (Constants as { manifest2?: { extra?: { expoGo?: { debuggerHost?: string } } } }).manifest2
      ?.extra?.expoGo?.debuggerHost ??
    "";
  const lanHost = hostUri ? hostUri.split(":")[0] : "";

  if (fromExtra) {
    // If the config points at localhost but we're on a device/emulator, remap.
    if (/localhost|127\.0\.0\.1/.test(fromExtra)) {
      if (Platform.OS === "android") return fromExtra.replace(/localhost|127\.0\.0\.1/, "10.0.2.2");
      if (lanHost && Platform.OS === "ios") return fromExtra.replace(/localhost|127\.0\.0\.1/, lanHost);
    }
    return fromExtra.replace(/\/$/, "");
  }

  const port = 8000;
  if (Platform.OS === "android") return `http://10.0.2.2:${port}`;
  if (lanHost) return `http://${lanHost}:${port}`;
  return `http://localhost:${port}`;
}

export const API_BASE = resolveBaseUrl();

export class ApiError extends Error {
  status: number;
  body: unknown;
  /** Laravel validation errors: { field: string[] } */
  errors?: Record<string, string[]>;
  constructor(status: number, message: string, body?: unknown) {
    super(message);
    this.name = "ApiError";
    this.status = status;
    this.body = body;
    if (body && typeof body === "object" && "errors" in body) {
      this.errors = (body as { errors?: Record<string, string[]> }).errors;
    }
  }
}

let authToken: string | null = null;
let onUnauthorized: (() => void) | null = null;

/** Called by the auth layer once a token is loaded/issued/cleared. */
export function setAuthToken(token: string | null) {
  authToken = token;
}

/** Register a callback fired when the API returns 401 (token expired/revoked). */
export function setUnauthorizedHandler(fn: (() => void) | null) {
  onUnauthorized = fn;
}

export const http: AxiosInstance = axios.create({
  baseURL: `${API_BASE}/api`,
  timeout: 20000,
  headers: {
    Accept: "application/json",
    // Skip ngrok-free's HTML interstitial so we always get JSON back.
    // Harmless when not tunnelling through ngrok.
    "ngrok-skip-browser-warning": "true",
  },
});

http.interceptors.request.use((config) => {
  if (authToken) {
    config.headers.Authorization = `Bearer ${authToken}`;
  }
  return config;
});

http.interceptors.response.use(
  (res) => res,
  (error: AxiosError) => {
    if (error.response) {
      const { status, data } = error.response;
      if (status === 401 && onUnauthorized) onUnauthorized();
      const message =
        (data && typeof data === "object" && "message" in data
          ? String((data as { message?: unknown }).message ?? "")
          : "") ||
        error.message ||
        `Request failed (${status})`;
      return Promise.reject(new ApiError(status, message, data));
    }
    return Promise.reject(
      new ApiError(0, `Network error contacting ${API_BASE}: ${error.message}`),
    );
  },
);
