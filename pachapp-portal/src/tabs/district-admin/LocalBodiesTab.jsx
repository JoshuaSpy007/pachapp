import React, { useState } from "react";
import { Building2, Plus } from "lucide-react";
import { EmptyState, Field, StatusBadge, inputCls, primaryBtnCls } from "../../components/ui";

export default function LocalBodiesTab({
  districtScope,
  localBodies,
  onAddLocalBody,
}) {
  const [form, setForm] = useState({
    code: "",
    name: "",
    type: "GRAMA_PANCHAYAT",
    officerName: "",
    officerUsername: "",
    officerPassword: "",
  });

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.name.trim() || !form.officerUsername.trim()) return;

    const cleanCode =
      form.code.trim().toLowerCase().replace(/\s+/g, "_") ||
      form.name.trim().toLowerCase().replace(/\s+/g, "_");

    onAddLocalBody({
      code: cleanCode,
      name: form.name.trim(),
      type: form.type,
      officerName: form.officerName.trim() || "Unassigned",
      officerUsername: form.officerUsername.trim().toLowerCase(),
      officerPassword: form.officerPassword.trim() || undefined,
    });

    setForm({
      code: "",
      name: "",
      type: "GRAMA_PANCHAYAT",
      officerName: "",
      officerUsername: "",
      officerPassword: "",
    });
  };

  return (
    <div className="grid grid-cols-1 xl:grid-cols-12 gap-6">
      <form
        onSubmit={handleSubmit}
        className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04)] space-y-4 h-fit"
      >
        <div>
          <h2 className="text-lg font-bold text-slate-900">
            Add Local Body &amp; IT Officer
          </h2>
          <p className="text-xs text-slate-500 mt-1">
            Creates the local body in {districtScope} and provisions its IT Officer login.
          </p>
        </div>

        <Field label="Local Body Name">
          <input
            required
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
            placeholder="e.g., Kalpetta Municipality"
            className={inputCls}
          />
        </Field>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
          <Field label="Unique Code" hint="Optional">
            <input
              value={form.code}
              onChange={(e) => setForm({ ...form, code: e.target.value })}
              placeholder="kalpetta_muni"
              className={inputCls}
            />
          </Field>

          <Field label="Type">
            <select
              value={form.type}
              onChange={(e) => setForm({ ...form, type: e.target.value })}
              className={inputCls}
            >
              <option value="GRAMA_PANCHAYAT">Grama Panchayat</option>
              <option value="MUNICIPALITY">Municipality</option>
              <option value="CORPORATION">Corporation</option>
            </select>
          </Field>
        </div>

        <Field label="IT Officer Full Name">
          <input
            value={form.officerName}
            onChange={(e) => setForm({ ...form, officerName: e.target.value })}
            placeholder="e.g., Anitha K."
            className={inputCls}
          />
        </Field>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
          <Field label="Officer Username">
            <input
              required
              value={form.officerUsername}
              onChange={(e) => setForm({ ...form, officerUsername: e.target.value })}
              placeholder="it.kalpetta"
              className={inputCls}
            />
          </Field>

          <Field label="Initial Password" hint="Default: Pachapp@123">
            <input
              type="password"
              value={form.officerPassword}
              onChange={(e) => setForm({ ...form, officerPassword: e.target.value })}
              placeholder="Optional"
              className={inputCls}
            />
          </Field>
        </div>

        <button type="submit" className={`${primaryBtnCls} w-full`}>
          <Plus className="w-4 h-4" /> Save Local Body
        </button>
      </form>

      <div className="xl:col-span-7 space-y-4">
        <h2 className="text-lg font-bold text-slate-900">Registered Local Bodies</h2>
        {localBodies.length === 0 ? (
          <EmptyState
            icon={Building2}
            title="No local bodies registered"
            description={`Local bodies added for ${districtScope} will appear here.`}
          />
        ) : (
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
            {localBodies.map((lb) => (
              <div
                key={lb.id}
                className="p-5 flex flex-wrap items-center justify-between gap-3 hover:bg-slate-50/70 transition-colors"
              >
                <div>
                  <div className="font-semibold text-slate-900 flex flex-wrap items-center gap-2">
                    <span>{lb.name}</span>
                    <span className="text-[11px] font-medium px-2 py-0.5 rounded-full bg-slate-100 text-slate-600">
                      {lb.type?.replace(/_/g, " ")}
                    </span>
                  </div>
                  <div className="text-xs text-slate-500 mt-1">
                    Code: <span className="font-mono text-slate-700">{lb.code}</span> • IT Officer:{" "}
                    <span className="font-medium text-slate-700">{lb.officerName}</span>{" "}
                    {lb.officerUsername && (
                      <span className="text-emerald-700 font-medium">@{lb.officerUsername}</span>
                    )}
                  </div>
                </div>
                <StatusBadge status={lb.status || "ACTIVE"} />
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
