import React from "react";

export function StatCard({ label, value, sub, icon: Icon, tone = "brand" }) {
  const subColor =
    tone === "rose"
      ? "text-rose-600"
      : tone === "amber"
      ? "text-amber-700"
      : tone === "muted"
      ? "text-stone-500"
      : "text-teal-700";

  return (
    <div className="bg-white rounded-2xl border border-stone-200/90 px-5 py-4.5 shadow-[0_1px_2px_rgba(28,25,23,0.03)] hover:border-stone-300 transition">
      <div className="flex items-start justify-between gap-3">
        <div className="text-[11px] font-semibold uppercase tracking-[0.06em] text-stone-500">
          {label}
        </div>
        {Icon && <Icon className="w-4 h-4 text-stone-400 shrink-0" />}
      </div>
      <div className="text-[1.75rem] font-extrabold text-stone-900 mt-1.5 leading-none tabular-nums">
        {value}
      </div>
      {sub && (
        <div className={`text-xs font-medium mt-2.5 ${subColor}`}>{sub}</div>
      )}
    </div>
  );
}

export function EmptyState({ icon: Icon, title, description, footnote }) {
  return (
    <div className="flex flex-col items-center justify-center text-center py-16 px-6">
      {Icon && (
        <div className="w-14 h-14 rounded-full bg-teal-50 text-teal-700 flex items-center justify-center mb-4">
          <Icon className="w-7 h-7 stroke-[1.7]" />
        </div>
      )}
      <h3 className="text-lg font-bold text-stone-900">{title}</h3>
      {description && (
        <p className="text-sm text-stone-500 mt-1.5 max-w-md">{description}</p>
      )}
      {footnote && (
        <p className="text-xs text-stone-400 mt-3">{footnote}</p>
      )}
    </div>
  );
}

const BADGE_MAP = {
  APPROVED: "bg-teal-50 text-teal-700 ring-1 ring-teal-200",
  ACTIVE: "bg-teal-50 text-teal-700 ring-1 ring-teal-200",
  RESOLVED: "bg-teal-50 text-teal-700 ring-1 ring-teal-200",
  PENDING: "bg-amber-50 text-amber-800 ring-1 ring-amber-200",
  PENDING_REVIEW: "bg-amber-50 text-amber-800 ring-1 ring-amber-200",
  OPEN: "bg-rose-50 text-rose-700 ring-1 ring-rose-200",
  REJECTED: "bg-rose-50 text-rose-700 ring-1 ring-rose-200",
};

export function StatusBadge({ status, label }) {
  const cls = BADGE_MAP[status] || "bg-stone-100 text-stone-700 ring-1 ring-stone-200";
  return (
    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold ${cls}`}>
      {label || status}
    </span>
  );
}

export function Field({ label, hint, children }) {
  return (
    <div className="space-y-1.5">
      <label className="block text-[11px] font-semibold uppercase tracking-[0.06em] text-stone-500">
        {label}
      </label>
      {children}
      {hint && <p className="text-[11px] text-stone-400">{hint}</p>}
    </div>
  );
}

export const inputCls =
  "w-full border border-stone-200 bg-white rounded-xl px-3.5 py-2.5 text-sm text-stone-900 placeholder:text-stone-400 shadow-[0_1px_2px_rgba(28,25,23,0.02)] focus:outline-none focus:ring-2 focus:ring-teal-700/20 focus:border-teal-700 transition";

export const primaryBtnCls =
  "inline-flex items-center justify-center gap-2 bg-[#0f766e] hover:bg-[#115e59] active:bg-[#134e4a] disabled:opacity-50 disabled:pointer-events-none text-white px-4 py-2.5 rounded-xl text-sm font-semibold shadow-sm transition cursor-pointer";

export const secondaryBtnCls =
  "inline-flex items-center justify-center gap-1.5 bg-white hover:bg-stone-50 border border-stone-200 text-stone-700 px-3.5 py-2 rounded-xl text-xs font-semibold shadow-[0_1px_2px_rgba(28,25,23,0.03)] transition cursor-pointer";

export const dangerBtnCls =
  "inline-flex items-center justify-center gap-1.5 bg-rose-600 hover:bg-rose-700 disabled:opacity-50 disabled:pointer-events-none text-white px-3.5 py-2 rounded-xl text-xs font-semibold shadow-sm transition cursor-pointer";
