"use client";

import { useState, type ReactNode } from "react";
import { Logo } from "@/components/Logo";
import {
  CloseIcon,
  DocumentIcon,
  HomeIcon,
  ImageIcon,
  MenuIcon,
  SettingsIcon,
} from "@/components/icons";

type NavItem = {
  label: string;
  icon: ReactNode;
  active?: boolean;
  soon?: boolean;
};

const NAV_ITEMS: NavItem[] = [
  { label: "Dashboard", icon: <HomeIcon />, active: true },
  { label: "Document Assistant", icon: <DocumentIcon />, soon: true },
  { label: "Screenshot Assistant", icon: <ImageIcon />, soon: true },
  { label: "Settings", icon: <SettingsIcon />, soon: true },
];

function NavList() {
  return (
    <nav aria-label="Main navigation" className="space-y-1">
      {NAV_ITEMS.map((item) =>
        item.active ? (
          <a
            key={item.label}
            href="#"
            aria-current="page"
            className="flex items-center gap-3 rounded-lg bg-indigo-50 px-3 py-2 text-sm font-medium text-indigo-700"
          >
            {item.icon}
            {item.label}
          </a>
        ) : (
          <span
            key={item.label}
            aria-disabled="true"
            className="flex cursor-not-allowed items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium text-slate-400"
          >
            {item.icon}
            <span className="flex-1">{item.label}</span>
            {item.soon && (
              <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-medium uppercase tracking-wide text-slate-500">
                Soon
              </span>
            )}
          </span>
        ),
      )}
    </nav>
  );
}

export function Sidebar() {
  const [open, setOpen] = useState(false);

  return (
    <>
      <header className="sticky top-0 z-30 flex items-center justify-between border-b border-slate-200 bg-white/90 px-4 py-3 backdrop-blur lg:hidden">
        <Logo />
        <button
          type="button"
          aria-label="Open navigation"
          aria-expanded={open}
          onClick={() => setOpen(true)}
          className="rounded-lg p-2 text-slate-600 hover:bg-slate-100 focus-visible:outline-2 focus-visible:outline-indigo-600"
        >
          <MenuIcon />
        </button>
      </header>

      {open && (
        <div className="fixed inset-0 z-40 lg:hidden">
          <button
            type="button"
            aria-label="Close navigation"
            onClick={() => setOpen(false)}
            className="absolute inset-0 bg-slate-900/40"
          />
          <div className="absolute inset-y-0 left-0 flex w-72 max-w-[85%] flex-col bg-white p-4 shadow-xl">
            <div className="mb-6 flex items-center justify-between">
              <Logo />
              <button
                type="button"
                aria-label="Close navigation"
                onClick={() => setOpen(false)}
                className="rounded-lg p-2 text-slate-600 hover:bg-slate-100"
              >
                <CloseIcon />
              </button>
            </div>
            <NavList />
          </div>
        </div>
      )}

      <aside className="hidden w-72 shrink-0 flex-col border-r border-slate-200 bg-white p-4 lg:flex">
        <Logo className="px-2 pb-6 pt-2" />
        <NavList />
        <p className="mt-auto px-3 pt-6 text-xs text-slate-400">
          DocuMind · Milestone 1 foundation
        </p>
      </aside>
    </>
  );
}
