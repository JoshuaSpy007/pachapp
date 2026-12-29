import React from "react";

export const KERALA_DISTRICTS = [
  "Thiruvananthapuram",
  "Kollam",
  "Pathanamthitta",
  "Alappuzha",
  "Kottayam",
  "Idukki",
  "Ernakulam",
  "Thrissur",
  "Palakkad",
  "Malappuram",
  "Kozhikode",
  "Wayanad",
  "Kannur",
  "Kasaragod",
];

export default function DistrictsMonitorTab({
  admins = [],
  escalations = [],
  selectedDistrict,
  onSelectDistrict,
}) {
  const rows = KERALA_DISTRICTS.map((district) => {
    const openEscalations = escalations.filter(
      (e) => e.district === district && e.status !== "RESOLVED"
    ).length;

    const assignedAdmins = admins.filter((a) => a.district === district).length;

    return {
      district,
      localBodies: 0, // Wire from backend / admin_local_bodies
      activeWorkers: 0, // Wire from backend / workers count
      totalKg: 0, // Wire from backend / pickups sum
      assignedAdmins,
      openEscalations,
    };
  });

  return (
    <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
      <div className="px-5 py-4 border-b border-slate-100 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="font-semibold text-slate-900">All 14 Kerala Districts</h2>
          <p className="text-xs text-slate-500">
            Select a district to filter admins, escalations, and exports to that scope.
          </p>
        </div>
        {selectedDistrict !== "ALL" && (
          <button
            onClick={() => onSelectDistrict("ALL")}
            className="text-xs font-medium px-3 py-1.5 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700"
          >
            Clear Filter ({selectedDistrict})
          </button>
        )}
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-sm text-left">
          <thead className="bg-slate-50 text-slate-600 text-xs uppercase border-b border-slate-200">
            <tr>
              <th className="py-3 px-4">District</th>
              <th className="py-3 px-4">Local Bodies</th>
              <th className="py-3 px-4">Active Workers</th>
              <th className="py-3 px-4">Total Kg</th>
              <th className="py-3 px-4">Open Escalations</th>
              <th className="py-3 px-4 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {rows.map((row) => {
              const isSelected = selectedDistrict === row.district;
              return (
                <tr
                  key={row.district}
                  className={isSelected ? "bg-emerald-50/70" : "hover:bg-slate-50"}
                >
                  <td className="py-3 px-4 font-medium text-slate-900">
                    {row.district}
                    {row.assignedAdmins > 0 && (
                      <span className="ml-2 text-xs font-normal text-slate-500">
                        ({row.assignedAdmins} admin{row.assignedAdmins > 1 ? "s" : ""})
                      </span>
                    )}
                  </td>
                  <td className="py-3 px-4 text-slate-600">{row.localBodies}</td>
                  <td className="py-3 px-4 text-slate-600">{row.activeWorkers}</td>
                  <td className="py-3 px-4 text-slate-600">{row.totalKg} kg</td>
                  <td className="py-3 px-4">
                    <span
                      className={`inline-flex px-2 py-0.5 rounded text-xs font-medium ${
                        row.openEscalations > 0
                          ? "bg-rose-100 text-rose-800"
                          : "bg-slate-100 text-slate-600"
                      }`}
                    >
                      {row.openEscalations}
                    </span>
                  </td>
                  <td className="py-3 px-4 text-right">
                    <button
                      onClick={() => onSelectDistrict(row.district)}
                      className={`px-3 py-1.5 rounded-lg text-xs font-medium transition ${
                        isSelected
                          ? "bg-emerald-700 text-white"
                          : "bg-slate-900 hover:bg-slate-800 text-white"
                      }`}
                    >
                      {isSelected ? "Viewing" : "View District"}
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
