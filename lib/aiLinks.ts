// FermachiAI in-app links (features F1/F2). The assistant emits Markdown links
// whose URL is a `fermachi:` token (e.g. `fermachi:listing/42`, `fermachi:discover?type=rental`);
// this maps each token to a real expo-router destination so tapping the link
// opens the right screen instead of a browser. Anything that isn't a known
// token returns null and is treated as a normal (external) link.

export type AiLinkTarget = string | { pathname: string; params: Record<string, string> };

/** Parse a `fermachi:` link into an expo-router target, or null if it isn't one. */
export function resolveAiLink(url: string | null | undefined): AiLinkTarget | null {
  if (!url) return null;
  const m = /^fermachi:\/{0,2}(.+)$/i.exec(url.trim());
  if (!m) return null;

  const [pathPart, queryPart] = m[1].split("?");
  const segs = pathPart.split("/").filter(Boolean);
  const type = queryParam(queryPart, "type");

  switch (segs[0]) {
    case "discover":
      return type ? { pathname: "/(tabs)/discover", params: { type } } : "/(tabs)/discover";
    case "listing":
      return segs[1] ? `/listing/${segs[1]}` : null;
    case "orders":
      return "/(tabs)/bookings";
    case "requests":
      return "/requests";
    case "farms":
      return "/(tabs)/farms";
    case "equipment":
      return "/equipment";
    case "sell":
      return "/listings/new";
    case "support":
      return "/support";
    case "ai":
      return "/ai";
    default:
      return null;
  }
}

function queryParam(query: string | undefined, key: string): string | null {
  if (!query) return null;
  for (const pair of query.split("&")) {
    const [k, v] = pair.split("=");
    if (k === key && v) return decodeURIComponent(v);
  }
  return null;
}
