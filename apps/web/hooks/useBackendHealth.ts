"use client";

import { useCallback, useEffect, useState } from "react";
import { HEALTH_POLL_INTERVAL_MS } from "@/lib/config";
import { fetchHealth } from "@/lib/health";

export type BackendState =
  | { phase: "checking" }
  | { phase: "connected"; service: string; latencyMs: number }
  | { phase: "disconnected"; message: string };

export function useBackendHealth() {
  const [state, setState] = useState<BackendState>({ phase: "checking" });
  const [attempt, setAttempt] = useState(0);

  const retry = useCallback(() => {
    setState({ phase: "checking" });
    setAttempt((n) => n + 1);
  }, []);

  useEffect(() => {
    const controller = new AbortController();

    async function check() {
      const result = await fetchHealth(controller.signal);
      if (controller.signal.aborted) return;
      setState(
        result.ok
          ? {
              phase: "connected",
              service: result.data.service,
              latencyMs: result.latencyMs,
            }
          : { phase: "disconnected", message: result.message },
      );
    }

    void check();
    const interval = setInterval(() => void check(), HEALTH_POLL_INTERVAL_MS);
    return () => {
      clearInterval(interval);
      controller.abort();
    };
  }, [attempt]);

  return { state, retry };
}
