import type { ReactNode } from "react";
import { UploadIcon } from "@/components/icons";

type Props = {
  icon: ReactNode;
  title: string;
  description: string;
  highlights: string[];
  uploadLabel: string;
  uploadHint: string;
  accent: "indigo" | "violet";
};

const accents = {
  indigo: "bg-indigo-50 text-indigo-600",
  violet: "bg-violet-50 text-violet-600",
} as const;

export function FeatureCard({
  icon,
  title,
  description,
  highlights,
  uploadLabel,
  uploadHint,
  accent,
}: Props) {
  return (
    <article className="flex flex-col rounded-2xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6">
      <div className="flex items-start justify-between gap-3">
        <span
          className={`flex h-11 w-11 items-center justify-center rounded-xl ${accents[accent]}`}
        >
          {icon}
        </span>
        <span className="rounded-full bg-slate-100 px-2.5 py-1 text-xs font-medium text-slate-600">
          Coming soon
        </span>
      </div>

      <h3 className="mt-4 text-lg font-semibold text-slate-900">{title}</h3>
      <p className="mt-1.5 text-sm leading-6 text-slate-600">{description}</p>

      <ul className="mt-4 space-y-1.5 text-sm text-slate-600">
        {highlights.map((item) => (
          <li key={item} className="flex items-center gap-2">
            <span className="h-1.5 w-1.5 rounded-full bg-slate-300" />
            {item}
          </li>
        ))}
      </ul>

      <div className="mt-6 rounded-xl border border-dashed border-slate-300 bg-slate-50 p-4 text-center">
        <UploadIcon className="mx-auto text-slate-400" />
        <p className="mt-2 text-sm font-medium text-slate-500">{uploadLabel}</p>
        <p className="mt-0.5 text-xs text-slate-400">{uploadHint}</p>
        <button
          type="button"
          disabled
          aria-disabled="true"
          title="Uploads are not available yet"
          className="mt-3 cursor-not-allowed rounded-lg bg-slate-200 px-3.5 py-1.5 text-sm font-medium text-slate-500"
        >
          Upload — coming soon
        </button>
      </div>
    </article>
  );
}
