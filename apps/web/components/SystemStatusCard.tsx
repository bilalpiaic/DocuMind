"use client";

import { API_BASE_URL } from "@/lib/config";
import type { BackendState } from "@/hooks/useBackendHealth";
import { BackendStatusPill } from "@/components/BackendStatus";
import { RefreshIcon } from "@/components/icons";

type Props = {
  state: BackendState;
  onRetry: () => void;
};

export function SystemStatusCard({ state, onRetry }: Props) {
  const checking = state.phase === "checking";

  return (
    <section
      aria-labelledby="system-status-heading"
      className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6"
    >
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 id="system-status-heading" className="text-base font-semibold text-slate-900">
          System status
        </h2>
        <BackendStatusPill state={state} />
      </div>

      <dl className="mt-4 grid gap-3 text-sm sm:grid-cols-3">
        <div>
          <dt className="text-slate-500">API endpoint</dt>
          <dd className="mt-0.5 break-all font-mono text-xs text-slate-800">
            {API_BASE_URL}/health
          </dd>
        </div>
        <div>
          <dt className="text-slate-500">Service</dt>
          <dd className="mt-0.5 text-slate-800">
            {state.phase === "connected" ? state.service : "—"}
          </dd>
        </div>
        <div>
          <dt className="text-slate-500">Response time</dt>
          <dd className="mt-0.5 text-slate-800">
            {state.phase === "connected" ? `${state.latencyMs} ms` : "—"}
          </dd>
        </div>
      </dl>

      {state.phase === "disconnected" && (
        <div
          role="alert"
          className="mt-4 rounded-xl border border-rose-200 bg-rose-50 p-3 text-sm text-rose-800"
        >
          <p className="font-medium">{state.message}</p>
          <p className="mt-1 text-rose-700">
            Start the API with{" "}
            <code className="rounded bg-rose-100 px-1 py-0.5 font-mono text-xs">
              uvicorn app.main:app --reload
            </code>{" "}
            from <code className="font-mono text-xs">apps/api</code>, then retry.
          </p>
        </div>
      )}

      <div className="mt-4">
        <button
          type="button"
          onClick={onRetry}
          disabled={checking}
          className="inline-flex items-center gap-2 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm font-medium text-slate-700 transition hover:bg-slate-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 disabled:cursor-not-allowed disabled:opacity-60"
        >
          <RefreshIcon
            width={16}
            height={16}
            className={checking ? "animate-spin" : undefined}
          />
          {checking ? "Checking…" : "Retry connection"}
        </button>
      </div>
    </section>
  );
}
