import React, { useMemo, useState } from "react";
import { QrCode, Home, CheckCircle2, Search } from "lucide-react";
import { EmptyState, StatusBadge, primaryBtnCls } from "../../components/ui";

export default function HouseholdApprovalsTab({ houses, onApproveHouse }) {
  const [filter, setFilter] = useState("ALL");
  const [wardFilter, setWardFilter] = useState("ALL");
  const [search, setSearch] = useState("");

  const wards = useMemo(() => {
    const set = new Set(houses.map((h) => h.ward).filter(Boolean));
    return ["ALL", ...Array.from(set)];
  }, [houses]);

  const pendingCount = houses.filter((h) => h.status === "PENDING").length;
  const approvedCount = houses.filter((h) => h.status === "APPROVED").length;

  const visible = houses.filter((h) => {
    if (filter === "PENDING" && h.status !== "PENDING") return false;
    if (filter === "APPROVED" && h.status !== "APPROVED") return false;
    if (wardFilter !== "ALL" && h.ward !== wardFilter) return false;
    if (search.trim()) {
      const q = search.trim().toLowerCase();
      return (
        (h.houseCode || "").toLowerCase().includes(q) ||
        (h.owner || "").toLowerCase().includes(q) ||
        (h.ward || "").toLowerCase().includes(q)
      );
    }
    return true;
  });

  return (
    <div className="bg-white rounded-2xl border border-stone-200/90 shadow-[0_1px_2px_rgba(28,25,23,0.03)] overflow-hidden">
      {/* Toolbar */}
      <div className="px-5 py-4 border-b border-stone-100 flex flex-wrap items-center justify-between gap-3">
        <div className="inline-flex items-center p-1 rounded-xl bg-stone-100 border border-stone-200/70">
          {[
            { id: "ALL", label: `All (${houses.length})` },
            { id: "PENDING", label: `Pending QR (${pendingCount})` },
            { id: "APPROVED", label: `Approved (${approvedCount})` },
          ].map((tab) => (
            <button
              key={tab.id}
              onClick={() => setFilter(tab.id)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition cursor-pointer ${
                filter === tab.id
                  ? "bg-white text-stone-900 shadow-xs"
                  : "text-stone-500 hover:text-stone-800"
              }`}
            >
              {tab.label}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <select
            value={wardFilter}
            onChange={(e) => setWardFilter(e.target.value)}
            className="h-9 px-3 rounded-xl border border-stone-200 bg-white text-xs font-semibold text-stone-700 focus:outline-none focus:ring-2 focus:ring-teal-700/20"
          >
            {wards.map((w) => (
              <option key={w} value={w}>
                {w === "ALL" ? "All Wards" : w}
              </option>
            ))}
          </select>

          <div className="relative">
            <Search className="w-3.5 h-3.5 text-stone-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search by ID, resident, or ward..."
              className="h-9 w-60 pl-8 pr-3 rounded-xl border border-stone-200 bg-white text-xs text-stone-800 placeholder:text-stone-400 focus:outline-none focus:ring-2 focus:ring-teal-700/20 focus:border-teal-700"
            />
          </div>
        </div>
      </div>

      {/* Table Header + Body */}
      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="bg-stone-50/80 text-stone-500 border-b border-stone-100">
            <tr>
              <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                Household ID
              </th>
              <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                Resident Name
              </th>
              <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                Ward
              </th>
              <th className="text-left px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                Status
              </th>
              <th className="text-right px-6 py-3 text-[11px] font-semibold uppercase tracking-[0.06em]">
                Action
              </th>
            </tr>
          </thead>
          {visible.length > 0 && (
            <tbody className="divide-y divide-stone-100">
              {visible.map((h) => (
                <tr key={h.id} className="hover:bg-stone-50/60 transition-colors">
                  <td className="px-6 py-4 font-semibold text-stone-900 whitespace-nowrap">
                    {h.houseCode || h.id}
                  </td>
                  <td className="px-6 py-4 text-stone-800 font-medium">
                    <div>{h.owner}</div>
                    {h.locality && (
                      <div className="text-xs text-stone-400 font-normal">{h.locality}</div>
                    )}
                  </td>
                  <td className="px-6 py-4 text-stone-600">{h.ward}</td>
                  <td className="px-6 py-4">
                    {h.qr ? (
                      <span className="inline-flex items-center gap-1.5 text-teal-800 bg-teal-50 ring-1 ring-teal-200 px-2.5 py-1 rounded-lg font-mono text-xs font-semibold">
                        <QrCode className="w-3.5 h-3.5" /> {h.qr}
                      </span>
                    ) : (
                      <StatusBadge status="PENDING" />
                    )}
                  </td>
                  <td className="px-6 py-4 text-right whitespace-nowrap">
                    {h.status === "PENDING" ? (
                      <button
                        onClick={() => onApproveHouse(h.id)}
                        className={`${primaryBtnCls} !py-1.5 !px-3 !text-xs`}
                      >
                        Approve &amp; Activate QR
                      </button>
                    ) : (
                      <span className="inline-flex items-center gap-1 text-xs font-semibold text-teal-700">
                        <CheckCircle2 className="w-3.5 h-3.5" /> Active
                      </span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          )}
        </table>
      </div>

      {visible.length === 0 && (
        <EmptyState
          icon={Home}
          title="No household registrations yet"
          description="Households registering from the PachApp mobile app will appear here for approval and QR activation."
        />
      )}
    </div>
  );
}
