import React, { useState } from "react";
import { Download, Send, FileSpreadsheet, AlertCircle } from "lucide-react";
import { EmptyState, StatusBadge, inputCls, dangerBtnCls } from "../../components/ui";

export default function ReportsIssuesTab({
  issues,
  onEscalate,
  onRaiseDirectEscalation,
  onExportCsv,
}) {
  const [summary, setSummary] = useState("");
  const [issueType, setIssueType] = useState("Operations Issue");

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!summary.trim()) return;
    onRaiseDirectEscalation?.({
      type: issueType,
      summary: summary.trim(),
    });
    setSummary("");
  };

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-2xl border border-slate-200/80 p-5 sm:p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-start gap-3.5">
          <div className="w-10 h-10 rounded-xl bg-slate-100 text-slate-700 flex items-center justify-center shrink-0">
            <FileSpreadsheet className="w-5 h-5" />
          </div>
          <div>
            <div className="font-bold text-slate-900">Panchayat Meeting Export</div>
            <div className="text-sm text-slate-500">
              Download approved worker totals and bonuses as a CSV spreadsheet.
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

      <form
        onSubmit={handleSubmit}
        className="bg-white rounded-2xl border border-slate-200/80 p-5 sm:p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04)] space-y-4"
      >
        <div>
          <h2 className="font-bold text-slate-900 text-base">
            Escalate an Issue to District Admin
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            Escalations immediately appear on the District Admin and State desks.
          </p>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
          <select
            value={issueType}
            onChange={(e) => setIssueType(e.target.value)}
            className={inputCls}
          >
            <option value="Operations Issue">Operations Issue</option>
            <option value="QR / Hardware Issue">QR / Hardware Issue</option>
            <option value="Disputed Weight / Fraud">Disputed Weight / Fraud</option>
            <option value="System / App Bug">System / App Bug</option>
          </select>
          <input
            required
            value={summary}
            onChange={(e) => setSummary(e.target.value)}
            placeholder="Describe the problem to escalate..."
            className={`sm:col-span-2 ${inputCls}`}
          />
        </div>
        <button type="submit" className={dangerBtnCls}>
          <Send className="w-3.5 h-3.5" /> Escalate to District Admin
        </button>
      </form>

      <div className="space-y-3">
        <h2 className="font-bold text-slate-900 text-base">Submitted Issues &amp; Escalations</h2>
        {issues.length === 0 ? (
          <EmptyState
            icon={AlertCircle}
            title="No issues recorded yet"
            description="Support tickets from households and escalated issues will appear here."
          />
        ) : (
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
            {issues.map((issue) => (
              <div
                key={issue.id}
                className="p-5 flex flex-wrap items-center justify-between gap-4 hover:bg-slate-50/70 transition-colors"
              >
                <div className="min-w-0">
                  <div className="font-semibold text-slate-900">{issue.summary}</div>
                  <div className="text-xs text-slate-500 mt-1 flex flex-wrap items-center gap-2">
                    <span>{issue.source}</span>
                    {issue.status && <StatusBadge status={issue.status} />}
                  </div>
                </div>
                {issue.escalated ? (
                  <span className="px-3 py-1.5 rounded-xl bg-amber-50 text-amber-800 ring-1 ring-amber-200 text-xs font-semibold shrink-0">
                    Escalated to District
                  </span>
                ) : (
                  <button
                    onClick={() => onEscalate(issue)}
                    className={dangerBtnCls}
                  >
                    Escalate to District
                  </button>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
