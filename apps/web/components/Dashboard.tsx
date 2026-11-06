"use client";

import { useBackendHealth } from "@/hooks/useBackendHealth";
import { BackendStatusPill } from "@/components/BackendStatus";
import { FeatureCard } from "@/components/FeatureCard";
import { DocumentIcon, ImageIcon } from "@/components/icons";
import { Sidebar } from "@/components/Sidebar";
import { SystemStatusCard } from "@/components/SystemStatusCard";

export function Dashboard() {
  const { state, retry } = useBackendHealth();

  return (
    <div className="flex min-h-screen flex-col lg:flex-row">
      <Sidebar />

      <main className="min-w-0 flex-1">
        <div className="mx-auto w-full max-w-5xl space-y-6 px-4 py-6 sm:px-6 lg:px-10 lg:py-10">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <p className="text-sm font-medium text-slate-500">Dashboard</p>
            <BackendStatusPill state={state} />
          </div>

          <section className="rounded-2xl bg-gradient-to-br from-indigo-600 to-violet-600 p-6 text-white shadow-sm sm:p-8">
            <h1 className="text-2xl font-semibold tracking-tight sm:text-3xl">
              Welcome to DocuMind
            </h1>
            <p className="mt-2 max-w-2xl text-sm leading-6 text-indigo-100 sm:text-base">
              Your assistant for documents and screenshots. Ask questions about
              files and images once the assistants launch. This is the
              foundation release: the interface and backend are connected, the
              AI features are not built yet.
            </p>
          </section>

          <SystemStatusCard state={state} onRetry={retry} />

          <section aria-labelledby="assistants-heading">
            <h2 id="assistants-heading" className="mb-3 text-base font-semibold text-slate-900">
              Assistants
            </h2>
            <div className="grid gap-4 md:grid-cols-2">
              <FeatureCard
                accent="indigo"
                icon={<DocumentIcon />}
                title="Document Assistant"
                description="Planned: upload documents, ask questions, get summaries with page citations."
                highlights={["Question answering", "Summaries", "Page citations"]}
                uploadLabel="Document upload"
                uploadHint="PDF and text files — not available yet"
              />
              <FeatureCard
                accent="violet"
                icon={<ImageIcon />}
                title="Screenshot Assistant"
                description="Planned: upload screenshots, extract text, understand visuals, and ask follow-ups."
                highlights={["Text extraction (OCR)", "Visual understanding", "Follow-up questions"]}
                uploadLabel="Screenshot upload"
                uploadHint="PNG and JPG images — not available yet"
              />
            </div>
          </section>
        </div>
      </main>
    </div>
  );
}
