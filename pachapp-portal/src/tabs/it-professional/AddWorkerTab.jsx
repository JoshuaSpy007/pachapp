import React, { useState } from "react";
import { UserPlus } from "lucide-react";
import { Field, inputCls, primaryBtnCls } from "../../components/ui";

export default function AddWorkerTab({ onAddWorker }) {
  const [form, setForm] = useState({
    name: "",
    email: "",
    password: "",
    phone: "",
    ward: "Ward 4",
    vehicleId: "",
  });

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.name.trim() || !form.email.trim() || !form.password.trim()) return;
    onAddWorker({
      name: form.name.trim(),
      email: form.email.trim().toLowerCase(),
      password: form.password.trim(),
      phone: form.phone.trim(),
      ward: form.ward.trim(),
      vehicleId: form.vehicleId.trim(),
    });
    setForm({ name: "", email: "", password: "", phone: "", ward: "Ward 4", vehicleId: "" });
  };

  return (
    <form
      onSubmit={handleSubmit}
      className="bg-white rounded-2xl border border-stone-200/90 shadow-[0_1px_2px_rgba(28,25,23,0.03)] overflow-hidden"
    >
      <div className="px-6 sm:px-8 py-5 border-b border-stone-100">
        <h2 className="text-base font-bold text-stone-900">
          Onboard Green Army Worker
        </h2>
        <p className="text-xs text-stone-500 mt-1">
          Assign the worker&apos;s login email and initial password. Workers sign in directly on the Flutter app—no separate sign-up needed.
        </p>
      </div>

      <div className="p-6 sm:p-8 space-y-5">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
          <Field label="Full Name">
            <input
              required
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
              placeholder="e.g., Sujatha K."
              className={inputCls}
            />
          </Field>

          <Field label="Mobile Number">
            <input
              value={form.phone}
              onChange={(e) => setForm({ ...form, phone: e.target.value })}
              placeholder="e.g., 9876543210"
              className={inputCls}
            />
          </Field>

          <Field label="Login Email" hint="Used to sign into the Worker App">
            <input
              required
              type="email"
              value={form.email}
              onChange={(e) => setForm({ ...form, email: e.target.value })}
              placeholder="e.g., sujatha@pachapp.local"
              className={inputCls}
            />
          </Field>

          <Field label="Initial Password" hint="Minimum 6 characters">
            <input
              required
              type="password"
              minLength={6}
              value={form.password}
              onChange={(e) => setForm({ ...form, password: e.target.value })}
              placeholder="Assign password"
              className={inputCls}
            />
          </Field>

          <Field label="Assigned Ward">
            <input
              value={form.ward}
              onChange={(e) => setForm({ ...form, ward: e.target.value })}
              placeholder="e.g., Ward 4"
              className={inputCls}
            />
          </Field>

          <Field
            label="Haritha Karma Sena / Cart ID"
            hint="Optional vehicle or collection cart identifier"
          >
            <input
              value={form.vehicleId}
              onChange={(e) => setForm({ ...form, vehicleId: e.target.value })}
              placeholder="e.g., HKS-W4-02"
              className={inputCls}
            />
          </Field>
        </div>

        <div className="pt-2">
          <button type="submit" className={primaryBtnCls}>
            <UserPlus className="w-4 h-4" />
            Create Worker Login &amp; Save
          </button>
        </div>
      </div>
    </form>
  );
}
