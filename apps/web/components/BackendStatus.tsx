"use client";

import type { BackendState } from "@/hooks/useBackendHealth";

const styles = {
  checking: {
    label: "Checking backend…",
    dot: "bg-amber-400 animate-pulse",
    pill: "border-amber-200 bg-amber-50 text-amber-800",
  },
  connected: {
    label: "Backend connected",
    dot: "bg-emerald-500",
    pill: "border-emerald-200 bg-emerald-50 text-emerald-800",
  },
  disconnected: {
    label: "Backend disconnected",
    dot: "bg-rose-500",
    pill: "border-rose-200 bg-rose-50 text-rose-800",
  },
} as const;

export function BackendStatusPill({ state }: { state: BackendState }) {
  const s = styles[state.phase];
  return (
    <span
      role="status"
      aria-live="polite"
      data-testid="backend-status"
      data-phase={state.phase}
      className={`inline-flex items-center gap-2 rounded-full border px-3 py-1 text-xs font-medium ${s.pill}`}
    >
      <span className={`h-2 w-2 rounded-full ${s.dot}`} />
      {s.label}
    </span>
  );
}
