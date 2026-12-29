import React from "react";
import { Send, CheckCircle2, ShieldCheck } from "lucide-react";
import { EmptyState, dangerBtnCls } from "../../components/ui";

export default function PlasticWarningsTab({ warnings, onSendWarning }) {
  if (warnings.length === 0) {
    return (
      <EmptyState
        icon={ShieldCheck}
        title="No plastic limit alerts"
        description="No households are currently flagged above their 3-month plastic limit."
      />
    );
  }

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
      {warnings.map((w) => (
        <div
          key={w.id}
          className="p-5 flex flex-wrap items-center justify-between gap-4 hover:bg-slate-50/70 transition-colors"
        >
          <div>
            <div className="font-semibold text-slate-900">
              {w.house} <span className="text-slate-400 font-normal">—</span> {w.owner}
            </div>
            <div className="text-sm text-slate-500 mt-0.5">
              Recorded plastic: <strong className="text-rose-700">{w.avgPlastic}</strong>{" "}
              (Limit: {w.limit})
            </div>
          </div>
          {w.notified ? (
            <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-emerald-50 text-emerald-700 ring-1 ring-emerald-200 text-xs font-semibold">
              <CheckCircle2 className="w-3.5 h-3.5" /> Alert Sent
            </span>
          ) : (
            <button
              onClick={() => onSendWarning(w.id)}
              className={dangerBtnCls}
            >
              <Send className="w-3.5 h-3.5" /> Send Warning
            </button>
          )}
        </div>
      ))}
    </div>
  );
}
