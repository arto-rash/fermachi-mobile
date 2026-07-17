import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
} from "react";
import { AppState, Platform } from "react-native";
import { useAuth, wasInteractiveAuthThisSession } from "./auth";
import { sha256Hex } from "./sha256";
import { deleteToken, getToken, setToken } from "./tokenStore";

/**
 * Bank-app style device lock.
 *
 * The session token never expires (Sanctum `expiration: null` + SecureStore),
 * so being signed in is permanent; what stands between a pocketed phone and the
 * account is this 4-digit PIN. Rules:
 *
 *  - set once, right after signing in or registering (forced, like a bank app);
 *  - asked on every cold start, and again after ~1 min in the background;
 *  - NOT asked right after an interactive login - the password was just typed;
 *  - 5 wrong attempts signs the account out (recovery = password login);
 *  - native only. Web has the browser session and its own habits.
 *
 * The PIN is stored salted+hashed in SecureStore, bound to the user id so a
 * different account on the same device starts fresh.
 */

const PIN_KEY = "fermachi_pin";
export const PIN_LENGTH = 4;
const MAX_ATTEMPTS = 5;
/** How long the app may sit in the background before it re-locks. */
const RELOCK_AFTER_MS = 60_000;

interface PinRecord {
  userId: number;
  salt: string;
  hash: string;
  attempts: number;
}

async function loadRecord(): Promise<PinRecord | null> {
  const raw = await getToken(PIN_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as PinRecord;
  } catch {
    return null;
  }
}

async function saveRecord(rec: PinRecord): Promise<void> {
  await setToken(PIN_KEY, JSON.stringify(rec));
}

function makeSalt(): string {
  let s = "";
  for (let i = 0; i < 16; i++) s += "abcdefghijklmnopqrstuvwxyz0123456789"[Math.floor(Math.random() * 36)];
  return s;
}

/**
 * - loading:  cold-start read of SecureStore still in flight
 * - setup:    signed in but no PIN for this account yet -> forced setup screen
 * - locked:   PIN exists and must be entered
 * - unlocked: business as usual (also the resting state when signed out / web)
 */
export type PinStatus = "loading" | "setup" | "locked" | "unlocked";

interface PinState {
  status: PinStatus;
  /** Wrong tries so far for the live code; resets on success. */
  attempts: number;
  maxAttempts: number;
  setPin: (pin: string) => Promise<void>;
  /** True = unlocked. False = wrong (state updates itself, incl. sign-out at the cap). */
  unlock: (pin: string) => Promise<boolean>;
  /** "Forgot my PIN": sign out, clear the record; password login starts over. */
  reset: () => Promise<void>;
}

const PinContext = createContext<PinState | undefined>(undefined);

export function PinProvider({ children }: { children: React.ReactNode }) {
  const { user, signOut } = useAuth();
  const [status, setStatus] = useState<PinStatus>(Platform.OS === "web" ? "unlocked" : "loading");
  const [attempts, setAttempts] = useState(0);
  const backgroundedAt = useRef<number | null>(null);

  // Decide the gate whenever the signed-in user changes (cold start, login,
  // logout, account switch).
  useEffect(() => {
    if (Platform.OS === "web") return;
    let cancelled = false;
    (async () => {
      if (!user) {
        setStatus("unlocked");
        return;
      }
      const rec = await loadRecord();
      if (cancelled) return;
      if (!rec || rec.userId !== user.id) {
        // No PIN for this account yet. A stale record from another account is
        // dropped, not honored - it is not this user's secret.
        setStatus("setup");
        setAttempts(0);
        return;
      }
      setAttempts(rec.attempts);
      // They typed the password seconds ago; demanding a PIN on top would be
      // security theater. Everything else (cold start with a restored token)
      // locks.
      setStatus(wasInteractiveAuthThisSession() ? "unlocked" : "locked");
    })();
    return () => {
      cancelled = true;
    };
  }, [user?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  // Re-lock after time away. "active -> background -> (a while) -> active".
  useEffect(() => {
    if (Platform.OS === "web") return;
    const sub = AppState.addEventListener("change", (next) => {
      if (next === "background") {
        backgroundedAt.current = Date.now();
      } else if (next === "active" && backgroundedAt.current != null) {
        const away = Date.now() - backgroundedAt.current;
        backgroundedAt.current = null;
        if (away > RELOCK_AFTER_MS) {
          setStatus((s) => (s === "unlocked" && user ? "locked" : s));
        }
      }
    });
    return () => sub.remove();
  }, [user?.id]); // eslint-disable-line react-hooks/exhaustive-deps

  const setPin = useCallback(
    async (pin: string) => {
      if (!user) return;
      const salt = makeSalt();
      await saveRecord({ userId: user.id, salt, hash: sha256Hex(`${pin}:${salt}`), attempts: 0 });
      setAttempts(0);
      setStatus("unlocked");
    },
    [user?.id], // eslint-disable-line react-hooks/exhaustive-deps
  );

  const unlock = useCallback(
    async (pin: string) => {
      const rec = await loadRecord();
      if (!rec) {
        setStatus("setup");
        return false;
      }
      if (sha256Hex(`${pin}:${rec.salt}`) === rec.hash) {
        await saveRecord({ ...rec, attempts: 0 });
        setAttempts(0);
        setStatus("unlocked");
        return true;
      }
      const nextAttempts = rec.attempts + 1;
      if (nextAttempts >= MAX_ATTEMPTS) {
        // Out of tries: drop the PIN and the session. Whoever this is can only
        // continue by knowing the password.
        await deleteToken(PIN_KEY);
        setAttempts(0);
        await signOut();
        setStatus("unlocked");
        return false;
      }
      await saveRecord({ ...rec, attempts: nextAttempts });
      setAttempts(nextAttempts);
      return false;
    },
    [signOut],
  );

  const reset = useCallback(async () => {
    await deleteToken(PIN_KEY);
    setAttempts(0);
    await signOut();
    setStatus("unlocked");
  }, [signOut]);

  return (
    <PinContext.Provider value={{ status, attempts, maxAttempts: MAX_ATTEMPTS, setPin, unlock, reset }}>
      {children}
    </PinContext.Provider>
  );
}

export function usePin(): PinState {
  const ctx = useContext(PinContext);
  if (!ctx) throw new Error("usePin must be used within PinProvider");
  return ctx;
}
