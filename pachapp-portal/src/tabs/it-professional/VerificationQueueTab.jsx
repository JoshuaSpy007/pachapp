import React from "react";
import { Scale, MapPin, CopyCheck, CheckCircle2, XCircle, ShieldCheck } from "lucide-react";
import { EmptyState, StatusBadge, primaryBtnCls, dangerBtnCls } from "../../components/ui";

export default function VerificationQueueTab({ flags, onResolveFlag }) {
  if (flags.length === 0) {
    return (
      <div className="bg-white rounded-2xl border border-stone-200/90 shadow-[0_1px_2px_rgba(28,25,23,0.03)] min-h-[380px] flex items-center justify-center">
        <EmptyState
          icon={ShieldCheck}
          title="Verification queue is clear"
          description="No flagged waste pickups are waiting for manual review right now."
          footnote="0 flagged pickups • Auto-sync active"
        />
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {flags.map((f) => (
        <div
          key={f.id}
          className="bg-white rounded-2xl border border-stone-200/90 p-5 sm:p-6 shadow-[0_1px_2px_rgba(28,25,23,0.03)] space-y-4"
        >
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap items-center gap-2.5">
              <span className="font-bold text-stone-900 text-base">{f.house}</span>
              <span className="text-xs px-2.5 py-0.5 rounded-full bg-amber-50 text-amber-800 ring-1 ring-amber-200 font-semibold">
                {f.reason}
              </span>
              <span className="text-xs text-stone-500">
                Worker: <span className="font-medium text-stone-700">{f.worker}</span>
              </span>
            </div>
            <StatusBadge status={f.status} />
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
            <div className="p-3.5 rounded-xl bg-stone-50 border border-stone-200/70 flex items-center gap-2.5 text-stone-700">
              <Scale className="w-4 h-4 text-teal-700 shrink-0" />
              <span>
                AI Predicted: <strong className="text-stone-900">{f.aiKg}</strong> vs Worker Entry:{" "}
                <strong className="text-stone-900">{f.workerKg}</strong>
              </span>
            </div>
            <div className="p-3.5 rounded-xl bg-stone-50 border border-stone-200/70 flex items-center gap-2.5 text-stone-700">
              {f.reason === "GPS_MISMATCH" ? (
                <MapPin className="w-4 h-4 text-amber-600 shrink-0" />
              ) : (
                <CopyCheck className="w-4 h-4 text-sky-600 shrink-0" />
              )}
              <span className="truncate">{f.note}</span>
            </div>
          </div>

          {f.status === "PENDING_REVIEW" && (
            <div className="flex flex-wrap gap-2.5 pt-1">
              <button
                onClick={() => onResolveFlag(f.id, "APPROVED")}
                className={`${primaryBtnCls} !py-2 !px-3.5 !text-xs`}
              >
                <CheckCircle2 className="w-4 h-4" /> Approve &amp; Credit Tokens
              </button>
              <button
                onClick={() => onResolveFlag(f.id, "REJECTED")}
                className={dangerBtnCls}
              >
                <XCircle className="w-4 h-4" /> Reject
              </button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}
