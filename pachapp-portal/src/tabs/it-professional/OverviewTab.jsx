import React from "react";
import { Truck, Scale, ClipboardCheck, AlertTriangle, Award } from "lucide-react";
import { StatCard } from "../../components/ui";

const DEFAULT_WARDS = ["Ward 1", "Ward 2", "Ward 3", "Ward 4"];

export default function OverviewTab({
  scopeLabel = "Meppadi Grama Panchayat",
  todayPickups = 0,
  yesterdayKg = 0,
  pendingCount = 0,
  warningCount = 0,
  topWorker,
  workers = [],
}) {
  const wardMap = new Map();
  DEFAULT_WARDS.forEach((w) => wardMap.set(w, null));
  workers.forEach((wk) => {
    const key = wk.ward || "Ward 4";
    wardMap.set(key, wk);
  });
  const wardRows = Array.from(wardMap.entries()).map(([ward, worker]) => ({
    ward,
    workerName: worker ? worker.name : "Unassigned",
    pickups: worker ? worker.houses : 0,
    active: Boolean(worker),
  }));

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-5">
      {/* Left Stacked KPI Cards */}
      <div className="lg:col-span-4 space-y-4">
        <StatCard
          label="Today's Pickups"
          value={todayPickups}
          sub={`Synced from worker app • ${workers.length} active worker${workers.length === 1 ? "" : "s"}`}
          icon={Truck}
          tone="brand"
        />
        <StatCard
          label="Yesterday's Total"
          value={`${yesterdayKg} kg`}
          sub={yesterdayKg > 0 ? "Approved pickups only" : "Approved pickups only • No data recorded"}
          icon={Scale}
          tone="muted"
        />
        <StatCard
          label="Pending Approvals"
          value={pendingCount}
          sub={`Waiting for QR activation • ${pendingCount} submission${pendingCount === 1 ? "" : "s"}`}
          icon={ClipboardCheck}
          tone={pendingCount > 0 ? "amber" : "muted"}
        />
        <StatCard
          label="High Plastic Alerts"
          value={warningCount}
          sub={
            warningCount > 0
              ? `${warningCount} household${warningCount === 1 ? "" : "s"} above limit`
              : "Exceeding ward plastic limit • All clear"
          }
          icon={AlertTriangle}
          tone={warningCount > 0 ? "rose" : "brand"}
        />
      </div>

      {/* Right Column: Ward Performance Table + Top Worker Card */}
      <div className="lg:col-span-8 space-y-5">
        <div className="bg-white rounded-2xl border border-stone-200/90 shadow-[0_1px_2px_rgba(28,25,23,0.03)] overflow-hidden">
          <div className="px-6 py-5 border-b border-stone-100">
            <h2 className="text-lg font-bold text-stone-900">
              Ward Performance &amp; Sync Log
            </h2>
            <p className="text-xs text-stone-500 mt-0.5">
              Live status across panchayat wards
            </p>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead className="bg-stone-50/80 text-stone-500 border-b border-stone-100">
                <tr>
                  <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                    Ward
                  </th>
                  <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                    Assigned Worker
                  </th>
                  <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                    Approved Houses
                  </th>
                  <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                    Status
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100">
                {wardRows.map((row) => (
                  <tr key={row.ward} className="hover:bg-stone-50/60 transition-colors">
                    <td className="px-6 py-3.5 font-medium text-stone-900">
                      {row.ward}
                    </td>
                    <td
                      className={`px-6 py-3.5 ${
                        row.active ? "text-stone-900 font-medium" : "text-stone-500"
                      }`}
                    >
                      {row.workerName}
                    </td>
                    <td className="px-6 py-3.5 text-stone-700 tabular-nums">
                      {row.pickups}
                    </td>
                    <td className="px-6 py-3.5">
                      {row.active ? (
                        <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-teal-700">
                          <span className="w-1.5 h-1.5 rounded-full bg-teal-600" />
                          Sync Active
                        </span>
                      ) : (
                        <span className="text-xs font-medium text-stone-500">
                          Scheduled
                        </span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="px-6 py-3.5 border-t border-stone-100 text-xs text-stone-400">
            Showing {wardRows.length} ward{wardRows.length === 1 ? "" : "s"} • Auto-sync active
          </div>
        </div>

        {/* Top Worker This Month Card */}
        <div className="relative bg-white rounded-2xl border border-stone-200/90 p-6 shadow-[0_1px_2px_rgba(28,25,23,0.03)] overflow-hidden">
          <div className="absolute left-0 top-0 bottom-0 w-1 bg-[#0f766e]" />
          <div className="flex items-start justify-between gap-4">
            <div>
              <div className="text-[11px] font-semibold uppercase tracking-[0.06em] text-stone-500">
                Top Worker This Month
              </div>
              <div className="text-2xl font-extrabold text-stone-900 mt-1.5">
                {topWorker ? topWorker.name : "No worker yet"}
              </div>
              <div className="text-xs text-stone-500 mt-1">
                {topWorker
                  ? `${topWorker.ward} • ${topWorker.kg} kg approved • Haritha Karma Sena`
                  : "Onboard a worker in the Add Worker tab to track rankings."}
              </div>
              {topWorker && (
                <div className="mt-3">
                  <span className="inline-flex items-center px-2.5 py-1 rounded-full bg-stone-100 text-stone-600 text-[11px] font-semibold">
                    Rank #1 • {scopeLabel}
                  </span>
                </div>
              )}
            </div>
            <Award className="w-5 h-5 text-stone-400 shrink-0" />
          </div>
        </div>
      </div>
    </div>
  );
}
