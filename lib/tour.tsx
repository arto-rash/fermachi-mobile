import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { Dimensions, type ScrollView, type View } from "react-native";
import { useAuth } from "./auth";
import { getToken, setToken } from "./tokenStore";

// First-run, in-app coach-mark tour. Runs once, after the user reaches the home
// tab for the first time (the intro slides + login already happened by then).
// The completion flag is stored cross-platform via the same store as the auth
// token, so it survives restarts. Re-runnable from Profile.
const TOUR_KEY = "fermachi_tour_done";

export type TourRect = { x: number; y: number; width: number; height: number };

/** Resolves the on-screen rect of a registered target at the moment it's asked. */
type MeasureFn = () => Promise<TourRect | null>;

export type TourStep = {
  id: string;
  // The screen this step lives on. The tour navigates here before showing it, so
  // the walkthrough can go inside every tab and screen.
  route?: string;
  // A registration key (see useTourTarget) for the element to spotlight, or null
  // for a centered card with no spotlight (welcome / done).
  target: string | null;
  titleKey: string;
  bodyKey: string;
};

// Ordered steps. The tour drives navigation itself (via `route`) and spotlights a
// real section on each screen, so it walks through Home, Discover, Orders, Offers,
// Profile, Farms and Equipment end to end.
export const TOUR_STEPS: TourStep[] = [
  { id: "welcome", route: "/(tabs)", target: null, titleKey: "tour.welcomeTitle", bodyKey: "tour.welcomeBody" },
  { id: "toggle", route: "/(tabs)", target: "toggle", titleKey: "tour.toggleTitle", bodyKey: "tour.toggleBody" },
  { id: "order", route: "/(tabs)", target: "order", titleKey: "tour.orderTitle", bodyKey: "tour.orderBody" },
  { id: "ai", route: "/(tabs)", target: "ai", titleKey: "tour.aiTitle", bodyKey: "tour.aiBody" },
  { id: "discoverSearch", route: "/(tabs)/discover", target: "discover.search", titleKey: "tour.discoverTitle", bodyKey: "tour.discoverBody" },
  { id: "discoverFilters", route: "/(tabs)/discover", target: "discover.filters", titleKey: "tour.discoverFiltersTitle", bodyKey: "tour.discoverFiltersBody" },
  { id: "requests", route: "/(tabs)/bookings", target: "bookings.requests", titleKey: "tour.requestsTitle", bodyKey: "tour.requestsBody" },
  { id: "orders", route: "/(tabs)/bookings", target: "bookings.filters", titleKey: "tour.ordersTitle", bodyKey: "tour.ordersBody" },
  { id: "messages", route: "/(tabs)/messages", target: "messages.list", titleKey: "tour.messagesTitle", bodyKey: "tour.messagesBody" },
  { id: "offers", route: "/(tabs)/listings", target: "listings.add", titleKey: "tour.offersTitle", bodyKey: "tour.offersBody" },
  { id: "profile", route: "/(tabs)/profile", target: "profile.header", titleKey: "tour.profileTitle", bodyKey: "tour.profileBody" },
  { id: "language", route: "/(tabs)/profile", target: "profile.language", titleKey: "tour.languageTitle", bodyKey: "tour.languageBody" },
  { id: "farms", route: "/(tabs)/farms", target: "farms.add", titleKey: "tour.farmsTitle", bodyKey: "tour.farmsBody" },
  { id: "equipment", route: "/equipment", target: "equipment.add", titleKey: "tour.equipmentTitle", bodyKey: "tour.equipmentBody" },
  { id: "done", route: "/(tabs)", target: null, titleKey: "tour.doneTitle", bodyKey: "tour.doneBody" },
];

type TourCtx = {
  stepIndex: number;
  running: boolean;
  step: TourStep | null;
  total: number;
  registerTarget: (key: string, measure: MeasureFn) => () => void;
  getTarget: (key: string) => MeasureFn | undefined;
  /** Start (or replay) the tour from the first step, ignoring the saved flag. */
  start: () => void;
  next: () => void;
  skip: () => void;
  /** Start only if the user has never completed the tour. */
  maybeStart: () => void;
};

const Context = createContext<TourCtx | undefined>(undefined);

export function TourProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [stepIndex, setStepIndex] = useState(-1);
  const [tourDone, setTourDone] = useState<boolean | null>(null);
  const targets = useRef(new Map<string, MeasureFn>());
  const startedRef = useRef(false);

  useEffect(() => {
    getToken(TOUR_KEY)
      .then((v) => setTourDone(v === "1"))
      .catch(() => setTourDone(false));
  }, []);

  // The tour only belongs to a signed-in session on the home tab. If the user
  // signs out (or a stale token is rejected), tear it down so the overlay never
  // floats over the login/onboarding screens, and let it re-arm on next sign-in.
  useEffect(() => {
    if (!user) {
      setStepIndex(-1);
      startedRef.current = false;
    }
  }, [user]);

  const registerTarget = useCallback((key: string, measure: MeasureFn) => {
    targets.current.set(key, measure);
    return () => {
      // Only drop it if a newer registration hasn't replaced it.
      if (targets.current.get(key) === measure) targets.current.delete(key);
    };
  }, []);

  const getTarget = useCallback((key: string) => targets.current.get(key), []);

  const finish = useCallback(() => {
    setStepIndex(-1);
    setTourDone(true);
    void setToken(TOUR_KEY, "1").catch(() => undefined);
  }, []);

  const start = useCallback(() => {
    startedRef.current = true;
    setStepIndex(0);
  }, []);

  const next = useCallback(() => {
    if (stepIndex < 0) return;
    if (stepIndex >= TOUR_STEPS.length - 1) finish();
    else setStepIndex(stepIndex + 1);
  }, [stepIndex, finish]);

  const skip = useCallback(() => finish(), [finish]);

  const maybeStart = useCallback(() => {
    // Require a signed-in user: expo-router transiently mounts the home tab
    // (initialRouteName) before the auth gate redirects a signed-out visitor to
    // login, and we must not kick off the tour during that flash.
    if (user && tourDone === false && !startedRef.current) start();
  }, [user, tourDone, start]);

  const step = stepIndex >= 0 ? TOUR_STEPS[stepIndex] : null;

  return (
    <Context.Provider
      value={{
        stepIndex,
        running: stepIndex >= 0,
        step,
        total: TOUR_STEPS.length,
        registerTarget,
        getTarget,
        start,
        next,
        skip,
        maybeStart,
      }}
    >
      {children}
    </Context.Provider>
  );
}

export function useTour(): TourCtx {
  const ctx = useContext(Context);
  if (!ctx) throw new Error("useTour must be used within a TourProvider");
  return ctx;
}

/** Lets a target scroll itself into view before being measured/spotlit. */
export type TourScroll = {
  ref: { current: ScrollView | null };
  offsetRef: { current: number };
};

/**
 * Attach the returned ref to any <View> to make it a spotlight target for the
 * tour. `key` must match a TourStep.target. Pass `scroll` for targets that live
 * inside a ScrollView and may be off-screen (e.g. the language card in Profile);
 * the target will scroll into view before the spotlight measures it.
 */
export function useTourTarget(key: string, scroll?: TourScroll) {
  const { registerTarget } = useTour();
  const ref = useRef<View | null>(null);
  const scrollRef = useRef(scroll);
  scrollRef.current = scroll;

  useEffect(() => {
    const measure: MeasureFn = () =>
      new Promise((resolve) => {
        const node = ref.current;
        if (!node) return resolve(null);
        node.measureInWindow((x, y, w, h) => {
          if (!w && !h) return resolve(null);
          const s = scrollRef.current;
          const winH = Dimensions.get("window").height;
          // If the target sits outside the comfortable middle band, scroll it in.
          if (s?.ref.current && (y < winH * 0.18 || y + h > winH * 0.82)) {
            const desired = winH * 0.32;
            const next = Math.max(0, s.offsetRef.current + (y - desired));
            s.ref.current.scrollTo({ y: next, animated: true });
            setTimeout(() => {
              const n2 = ref.current;
              if (!n2) return resolve(null);
              n2.measureInWindow((x2, y2, w2, h2) =>
                resolve(w2 || h2 ? { x: x2, y: y2, width: w2, height: h2 } : null),
              );
            }, 380);
          } else {
            resolve({ x, y, width: w, height: h });
          }
        });
      });
    return registerTarget(key, measure);
  }, [key, registerTarget]);
  return ref;
}
