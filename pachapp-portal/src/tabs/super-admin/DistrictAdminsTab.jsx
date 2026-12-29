import React, { useState } from "react";
import { ShieldCheck, Plus } from "lucide-react";
import { EmptyState, Field, StatusBadge, inputCls, primaryBtnCls } from "../../components/ui";

const KERALA_DISTRICTS = [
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

export default function DistrictAdminsTab({ admins, onAddAdmin }) {
  const [form, setForm] = useState({
    district: "Wayanad",
    name: "",
    username: "",
    password: "",
  });

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.name.trim() || !form.username.trim()) return;

    onAddAdmin({
      district: form.district,
      name: form.name.trim(),
      username: form.username.trim().toLowerCase(),
      password: form.password.trim() || undefined,
    });

    setForm((prev) => ({ ...prev, name: "", username: "", password: "" }));
  };

  return (
    <div className="grid grid-cols-1 xl:grid-cols-12 gap-6">
      <form
        onSubmit={handleSubmit}
        className="xl:col-span-5 bg-white rounded-2xl border border-slate-200/80 p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04)] space-y-4 h-fit"
      >
        <div>
          <h2 className="text-lg font-bold text-slate-900">Assign District Admin</h2>
          <p className="text-xs text-slate-500 mt-1">
            Create a district-level administrator account with JWT login access.
          </p>
        </div>

        <Field label="District">
          <select
            value={form.district}
            onChange={(e) => setForm({ ...form, district: e.target.value })}
            className={inputCls}
          >
            {KERALA_DISTRICTS.map((d) => (
              <option key={d} value={d}>
                {d}
              </option>
            ))}
          </select>
        </Field>

        <Field label="Full Name">
          <input
            required
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
            placeholder="District Admin full name"
            className={inputCls}
          />
        </Field>

        <Field label="Username">
          <input
            required
            value={form.username}
            onChange={(e) => setForm({ ...form, username: e.target.value })}
            placeholder="e.g., admin.wayanad2"
            className={inputCls}
          />
        </Field>

        <Field label="Initial Password" hint="Default: Kerala@2026">
          <input
            type="password"
            value={form.password}
            onChange={(e) => setForm({ ...form, password: e.target.value })}
            placeholder="Optional"
            className={inputCls}
          />
        </Field>

        <button type="submit" className={`${primaryBtnCls} w-full`}>
          <Plus className="w-4 h-4" /> Save District Admin
        </button>
      </form>

      <div className="xl:col-span-7 space-y-4">
        <h2 className="text-lg font-bold text-slate-900">Assigned District Admins</h2>
        {admins.length === 0 ? (
          <EmptyState
            icon={ShieldCheck}
            title="No district admins recorded"
            description="Assign a district admin to manage local bodies across Kerala."
          />
        ) : (
          <div className="bg-white rounded-2xl border border-slate-200/80 shadow-[0_1px_2px_rgba(15,23,42,0.04)] divide-y divide-slate-100 overflow-hidden">
            {admins.map((a) => (
              <div
                key={a.id}
                className="p-4 sm:px-5 flex flex-wrap items-center justify-between gap-3 hover:bg-slate-50/70 transition-colors"
              >
                <div>
                  <div className="font-semibold text-slate-900">{a.district}</div>
                  <div className="text-xs text-slate-500 mt-0.5">
                    {a.name} • <span className="text-emerald-700 font-medium">@{a.username}</span>
                  </div>
                </div>
                <StatusBadge status={a.status || "ACTIVE"} />
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
