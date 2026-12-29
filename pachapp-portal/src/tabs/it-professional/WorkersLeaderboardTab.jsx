import React from "react";
import { Award, Users } from "lucide-react";
import { EmptyState } from "../../components/ui";

export default function WorkersLeaderboardTab({ workers }) {
  if (workers.length === 0) {
    return (
      <EmptyState
        icon={Users}
        title="No Green Army workers yet"
        description='Use the "Add Worker" tab to onboard your team and track their leaderboard.'
      />
    );
  }

  const sorted = [...workers].sort((a, b) => b.kg - a.kg);

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] overflow-hidden">
      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="bg-slate-50/80 text-slate-500 border-b border-slate-200/80">
            <tr>
              <th className="text-left px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Worker</th>
              <th className="text-left px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Ward</th>
              <th className="text-right px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Houses</th>
              <th className="text-right px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Approved Kg</th>
              <th className="text-right px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Bonuses</th>
              <th className="text-right px-5 py-3.5 text-xs font-semibold uppercase tracking-wider">Manual Edits</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {sorted.map((w, idx) => (
              <tr key={w.id} className="hover:bg-slate-50/70 transition-colors">
                <td className="px-5 py-4 font-semibold text-slate-900">
                  <div className="flex items-center gap-2.5">
                    {idx === 0 && w.kg > 0 ? (
                      <span className="w-6 h-6 rounded-full bg-amber-100 text-amber-700 flex items-center justify-center shrink-0">
                        <Award className="w-3.5 h-3.5" />
                      </span>
                    ) : (
                      <span className="w-6 h-6 rounded-full bg-slate-100 text-slate-500 text-xs font-bold flex items-center justify-center shrink-0 tabular-nums">
                        {idx + 1}
                      </span>
                    )}
                    <div>
                      <div>{w.name}</div>
                      {w.email && (
                        <div className="text-[11px] font-normal text-slate-500">{w.email}</div>
                      )}
                    </div>
                    {w.highEditRate && (
                      <span className="text-[11px] font-semibold bg-amber-50 text-amber-800 ring-1 ring-amber-200 px-2 py-0.5 rounded-full">
                        High Edit Rate
                      </span>
                    )}
                  </div>
                </td>
                <td className="px-5 py-4 text-slate-600">{w.ward}</td>
                <td className="px-5 py-4 text-right text-slate-700 tabular-nums">{w.houses}</td>
                <td className="px-5 py-4 text-right font-bold text-emerald-700 tabular-nums">
                  {w.kg} kg
                </td>
                <td className="px-5 py-4 text-right text-slate-700 tabular-nums">₹{w.bonuses}</td>
                <td className="px-5 py-4 text-right text-slate-500 tabular-nums">{w.edits}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
