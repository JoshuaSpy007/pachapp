import React from "react";
import { CheckCircle2, AlertOctagon } from "lucide-react";
import { EmptyState, StatusBadge, primaryBtnCls } from "../../components/ui";

export default function EscalationsTab({ escalations, onResolveEscalation }) {
  if (escalations.length === 0) {
    return (
      <EmptyState
        icon={AlertOctagon}
        title="No escalations in your district"
        description="Issues escalated by local-body IT Professionals will appear here."
      />
    );
  }

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
      {escalations.map((item) => (
        <div
          key={item.id}
          className="p-5 flex flex-wrap items-center justify-between gap-4 hover:bg-slate-50/70 transition-colors"
        >
          <div className="min-w-0">
            <div className="font-semibold text-slate-900">{item.summary}</div>
            <div className="text-xs text-slate-500 mt-1 flex flex-wrap items-center gap-2">
              <span className="font-medium text-slate-700">{item.localBody}</span>
              <span>•</span>
              <span>{item.type}</span>
              <StatusBadge status={item.status} />
            </div>
          </div>
          {item.status !== "RESOLVED" ? (
            <button
              onClick={() => onResolveEscalation?.(item.id)}
              className={`${primaryBtnCls} !py-1.5 !px-3.5 !text-xs`}
            >
              <CheckCircle2 className="w-3.5 h-3.5" /> Mark Resolved
            </button>
          ) : (
            <StatusBadge status="RESOLVED" />
          )}
        </div>
      ))}
    </div>
  );
}
