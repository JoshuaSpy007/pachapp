import React, { useState } from "react";
import { CheckCircle2, AlertOctagon, Filter } from "lucide-react";
import { EmptyState, StatusBadge, inputCls, primaryBtnCls } from "../../components/ui";

export default function SuperEscalationsTab({ escalations, onResolveEscalation }) {
  const [districtFilter, setDistrictFilter] = useState("ALL");

  const districts = [
    "ALL",
    ...Array.from(new Set(escalations.map((e) => e.district).filter(Boolean))),
  ];

  const visible =
    districtFilter === "ALL"
      ? escalations
      : escalations.filter((e) => e.district === districtFilter);

  if (escalations.length === 0) {
    return (
      <EmptyState
        icon={AlertOctagon}
        title="No statewide escalations"
        description="Escalations raised from any district will appear here for monitoring and resolution."
      />
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center gap-3">
        <span className="inline-flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-slate-500">
          <Filter className="w-3.5 h-3.5" /> District
        </span>
        <select
          value={districtFilter}
          onChange={(e) => setDistrictFilter(e.target.value)}
          className={`${inputCls} !w-auto !py-1.5 !text-xs`}
        >
          {districts.map((d) => (
            <option key={d} value={d}>
              {d === "ALL" ? "All Districts" : d}
            </option>
          ))}
        </select>
      </div>

      <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
        {visible.map((item) => (
          <div
            key={item.id}
            className="p-5 flex flex-wrap items-center justify-between gap-4 hover:bg-slate-50/70 transition-colors"
          >
            <div className="min-w-0">
              <div className="font-semibold text-slate-900">{item.summary}</div>
              <div className="text-xs text-slate-500 mt-1 flex flex-wrap items-center gap-2">
                {item.district && (
                  <span className="font-semibold text-emerald-700">{item.district}</span>
                )}
                <span>•</span>
                <span>{item.localBody}</span>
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
    </div>
  );
}
