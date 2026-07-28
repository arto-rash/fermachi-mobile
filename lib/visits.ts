import { AppState } from "react-native";
import { http, setVisitorId } from "./api";
import { getToken, setToken } from "./tokenStore";

// Anonymous traffic beacon for the admin stats (platform "mobile"): a "visit"
// on cold start (and again after 30+ min in the background), then a heartbeat
// every 2 minutes while the app is foregrounded. That heartbeat is what the
// admin "live right now" count reads. The id is a random token with no
// identity; failures stay silent — analytics must never surface as an error.
const STORAGE_KEY = "fermachi_visitor_id";
const HEARTBEAT_MS = 2 * 60 * 1000;
const SESSION_GAP_MS = 30 * 60 * 1000;

let visitorId: string | null = null;
let lastSeen = 0;
let started = false;

/** Random 32-hex id (Hermes has no crypto.randomUUID). */
function makeId(): string {
  return Array.from({ length: 32 }, () => Math.floor(Math.random() * 16).toString(16)).join("");
}

function ping(newSession: boolean) {
  if (!visitorId) return;
  lastSeen = Date.now();
  http
    .post("/metrics/visit", { visitor_id: visitorId, platform: "mobile", new_session: newSession })
    .catch(() => undefined);
}

/** Call once from the root layout. */
export async function startVisitTracking(): Promise<void> {
  if (started) return;
  started = true;

  visitorId = await getToken(STORAGE_KEY);
  if (!visitorId) {
    visitorId = makeId();
    await setToken(STORAGE_KEY, visitorId);
  }
  setVisitorId(visitorId); // -> X-Visitor-Id on every API request

  ping(true); // cold start = a new session

  setInterval(() => {
    if (AppState.currentState === "active") ping(false);
  }, HEARTBEAT_MS);

  // Coming back after a long background counts as a fresh visit.
  AppState.addEventListener("change", (state) => {
    if (state === "active" && Date.now() - lastSeen > SESSION_GAP_MS) ping(true);
  });
}
