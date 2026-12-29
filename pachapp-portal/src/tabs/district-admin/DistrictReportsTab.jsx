import React from "react";
import { Download, FileSpreadsheet } from "lucide-react";

export default function DistrictReportsTab({ onExportCsv }) {
  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex flex-wrap items-center justify-between gap-4">
      <div className="flex items-start gap-3.5">
        <div className="w-10 h-10 rounded-xl bg-slate-100 text-slate-700 flex items-center justify-center shrink-0">
          <FileSpreadsheet className="w-5 h-5" />
        </div>
        <div>
          <div className="font-bold text-slate-900">District Summary Export</div>
          <div className="text-sm text-slate-500">
            Export registered local bodies and assigned IT officers as CSV.
          </div>
        </div>
      </div>
      <button
        onClick={onExportCsv}
        className="inline-flex items-center gap-2 bg-slate-900 hover:bg-slate-800 text-white px-4 py-2.5 rounded-xl text-sm font-semibold shadow-sm transition cursor-pointer"
      >
        <Download className="w-4 h-4" /> Export CSV
      </button>
    </div>
  );
}
