import { createContext, useContext, useEffect, useState, type ReactNode } from "react";
import { getToken, setToken } from "./tokenStore";

// First-launch walkthrough flag. Stored cross-platform (SecureStore on native,
// localStorage on web) via the same generic store as the auth token. The
// context lets the gate in _layout react the moment the walkthrough is finished,
// so completing it doesn't bounce back to /onboarding.
const ONBOARDED_KEY = "fermachi_onboarded";

// Whether the intro slides were shown this launch (via the pre-login onboarding
// screen). Registration re-shows the intro only when they weren't — so a fresh
// install that just saw them doesn't get them twice, while a returning device
// (already onboarded) still gets the presentation after signing up (#12).
let introSeenThisSession = false;
export function markIntroSeen() {
  introSeenThisSession = true;
}
export function wasIntroSeenThisSession() {
  return introSeenThisSession;
}

type OnboardingCtx = {
  /** null while the flag is loading; then true once the walkthrough is done. */
  onboarded: boolean | null;
  complete: () => Promise<void>;
};

const Context = createContext<OnboardingCtx>({ onboarded: null, complete: async () => {} });

export function OnboardingProvider({ children }: { children: ReactNode }) {
  const [onboarded, setOnboarded] = useState<boolean | null>(null);

  useEffect(() => {
    getToken(ONBOARDED_KEY)
      .then((v) => setOnboarded(v === "1"))
      .catch(() => setOnboarded(false));
  }, []);

  async function complete() {
    await setToken(ONBOARDED_KEY, "1").catch(() => undefined);
    setOnboarded(true);
  }

  return <Context.Provider value={{ onboarded, complete }}>{children}</Context.Provider>;
}

export function useOnboarding() {
  return useContext(Context);
}
