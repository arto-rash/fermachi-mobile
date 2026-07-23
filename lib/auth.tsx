import {
  deleteToken,
  getToken,
  setToken as persistToken,
} from "./tokenStore";
import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { ApiError, setAuthToken, setUnauthorizedHandler } from "./api";
import { AuthApi, RegisterBody } from "./services";
import type { Role, User } from "./types";

const TOKEN_KEY = "hf_token";

interface AuthState {
  user: User | null;
  token: string | null;
  loading: boolean; // initial token bootstrap
  /** @param phone E.164 Azerbaijani mobile – the account identity. */
  signIn: (phone: string, password: string) => Promise<void>;
  signUp: (body: RegisterBody) => Promise<void>;
  signOut: () => Promise<void>;
  refresh: () => Promise<void>;
  updateProfile: (body: Parameters<typeof AuthApi.updateProfile>[0]) => Promise<User>;
  hasRole: (role: Role) => boolean;
  primaryRole: Role | null;
}

const AuthContext = createContext<AuthState | undefined>(undefined);

/** Priority order when a user has multiple roles. */
function pickPrimaryRole(roles: Role[] = []): Role | null {
  for (const r of ["admin", "member"] as Role[]) {
    if (roles.includes(r)) return r;
  }
  return roles[0] ?? null;
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [token, setToken] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const signingOut = useRef(false);

  const persist = useCallback(async (next: string | null) => {
    setToken(next);
    setAuthToken(next);
    if (next) await persistToken(TOKEN_KEY, next);
    else await deleteToken(TOKEN_KEY);
  }, []);

  const signOut = useCallback(async () => {
    if (signingOut.current) return;
    signingOut.current = true;
    try {
      if (token) await AuthApi.logout().catch(() => undefined);
    } finally {
      setUser(null);
      await persist(null);
      signingOut.current = false;
    }
  }, [token, persist]);

  // Bootstrap: load a stored token and validate it.
  useEffect(() => {
    (async () => {
      try {
        const stored = await getToken(TOKEN_KEY);
        if (stored) {
          setAuthToken(stored);
          setToken(stored);
          try {
            const me = await AuthApi.me();
            setUser(me);
          } catch (e) {
            // expired / revoked -> clear
            if (e instanceof ApiError && e.status === 401) {
              await persist(null);
            }
          }
        }
      } finally {
        setLoading(false);
      }
    })();
  }, [persist]);

  // Wire a global 401 handler so any request can trigger a clean sign-out.
  useEffect(() => {
    setUnauthorizedHandler(() => {
      setUser(null);
      void persist(null);
    });
    return () => setUnauthorizedHandler(null);
  }, [persist]);

  const signIn = useCallback(
    async (phone: string, password: string) => {
      const res = await AuthApi.login(phone, password);
      await persist(res.token);
      setUser(res.user);
    },
    [persist],
  );

  const signUp = useCallback(
    async (body: RegisterBody) => {
      const res = await AuthApi.register(body);
      await persist(res.token);
      setUser(res.user);
    },
    [persist],
  );

  const refresh = useCallback(async () => {
    try {
      const me = await AuthApi.me();
      setUser(me);
    } catch {
      /* ignore */
    }
  }, []);

  const updateProfile = useCallback<AuthState["updateProfile"]>(async (body) => {
    const updated = await AuthApi.updateProfile(body);
    setUser(updated);
    return updated;
  }, []);

  const value = useMemo<AuthState>(
    () => ({
      user,
      token,
      loading,
      signIn,
      signUp,
      signOut,
      refresh,
      updateProfile,
      hasRole: (role: Role) => user?.roles?.includes(role) ?? false,
      primaryRole: pickPrimaryRole(user?.roles),
    }),
    [user, token, loading, signIn, signUp, signOut, refresh, updateProfile],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthState {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within an AuthProvider");
  return ctx;
}
