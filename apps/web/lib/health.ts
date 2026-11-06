import { API_BASE_URL, HEALTH_TIMEOUT_MS } from "@/lib/config";

export type HealthResponse = {
  status: string;
  service: string;
};

export type HealthResult =
  | { ok: true; data: HealthResponse; latencyMs: number }
  | { ok: false; reason: "timeout" | "offline" | "bad-response"; message: string };

function isHealthResponse(value: unknown): value is HealthResponse {
  if (typeof value !== "object" || value === null) return false;
  const v = value as Record<string, unknown>;
  return v.status === "ok" && typeof v.service === "string";
}

export async function fetchHealth(signal?: AbortSignal): Promise<HealthResult> {
  const controller = new AbortController();
  let timedOut = false;
  const timer = setTimeout(() => {
    timedOut = true;
    controller.abort();
  }, HEALTH_TIMEOUT_MS);
  const onExternalAbort = () => controller.abort();
  signal?.addEventListener("abort", onExternalAbort);

  const started = performance.now();
  try {
    const response = await fetch(`${API_BASE_URL}/health`, {
      cache: "no-store",
      signal: controller.signal,
    });
    if (!response.ok) {
      return {
        ok: false,
        reason: "bad-response",
        message: `Backend responded with HTTP ${response.status}.`,
      };
    }
    const data: unknown = await response.json();
    if (!isHealthResponse(data)) {
      return {
        ok: false,
        reason: "bad-response",
        message: "Backend returned an unexpected /health payload.",
      };
    }
    return { ok: true, data, latencyMs: Math.round(performance.now() - started) };
  } catch {
    if (timedOut) {
      return {
        ok: false,
        reason: "timeout",
        message: `No response within ${HEALTH_TIMEOUT_MS / 1000}s.`,
      };
    }
    return {
      ok: false,
      reason: "offline",
      message: "Could not reach the backend. Is it running?",
    };
  } finally {
    clearTimeout(timer);
    signal?.removeEventListener("abort", onExternalAbort);
  }
}
