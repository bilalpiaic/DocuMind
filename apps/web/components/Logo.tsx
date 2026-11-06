export function Logo({ className = "" }: { className?: string }) {
  return (
    <div className={`flex items-center gap-2.5 ${className}`}>
      <span
        aria-hidden
        className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-indigo-500 to-violet-600 text-sm font-bold text-white shadow-sm"
      >
        D
      </span>
      <span className="text-lg font-semibold tracking-tight text-slate-900">
        Docu<span className="text-indigo-600">Mind</span>
      </span>
    </div>
  );
}
