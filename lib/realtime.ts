import Echo from "laravel-echo";
import * as PusherRN from "pusher-js/react-native";
import { REVERB } from "./api";

// pusher-js's React Native build exports the class as a *named* `Pusher` at
// runtime (no default export), even though its TypeScript types declare a
// default. A plain `import Pusher from …` therefore yields the module object,
// not the class, and Echo's `new this.options.Pusher()` throws "constructor is
// not callable". Normalize across both shapes:
const Pusher = ((PusherRN as Record<string, unknown>).Pusher ??
  (PusherRN as { default?: unknown }).default ??
  PusherRN) as typeof import("pusher-js/react-native").default;

/**
 * Real-time transport (Laravel Reverb over the Pusher protocol). One Echo
 * instance per signed-in session; rebuilt on login, torn down on logout.
 *
 * Channels we use:
 *  - `App.Models.User.{id}`  → notifications (`.notification.created`) +
 *    cross-screen message badges (`.message.sent`)
 *  - `conversation.{id}`     → a thread's live messages (subscribed on the
 *    conversation screen)
 *
 * Everything degrades gracefully: if Reverb is unreachable the app keeps
 * working via its slow polling fallback.
 */
let echo: Echo<"reverb"> | null = null;
let currentToken: string | null = null;

export function connectRealtime(token: string): Echo<"reverb"> {
  // Reuse the existing connection if the token hasn't changed.
  if (echo && currentToken === token) return echo;
  disconnectRealtime();

  currentToken = token;
  echo = new Echo({
    broadcaster: "reverb",
    Pusher,
    key: REVERB.key,
    wsHost: REVERB.host,
    wsPort: REVERB.port,
    wssPort: REVERB.port,
    forceTLS: REVERB.scheme === "https",
    enabledTransports: ["ws", "wss"],
    authEndpoint: REVERB.authEndpoint,
    bearerToken: token,
    auth: { headers: { Accept: "application/json", "ngrok-skip-browser-warning": "true" } },
  });
  return echo;
}

export function getRealtime(): Echo<"reverb"> | null {
  return echo;
}

export function disconnectRealtime(): void {
  if (echo) {
    try {
      echo.disconnect();
    } catch {
      // ignore teardown errors
    }
    echo = null;
  }
  currentToken = null;
}
