import React, { useEffect, useState } from "react";
import { CalendarDays, Send } from "lucide-react";
import { EmptyState, Field, inputCls, primaryBtnCls } from "../../components/ui";

export default function TaskCalendarTab({ workers, tasks, onCreateTask }) {
  const [form, setForm] = useState({
    workerId: workers[0]?.id ? String(workers[0].id) : "",
    ward: workers[0]?.ward || "Ward 4",
    schedule: "Dec 22, 9:00 AM - 1:00 PM",
    target: "250 houses by the 18th",
  });

  useEffect(() => {
    if (!form.workerId && workers.length > 0) {
      setForm((prev) => ({
        ...prev,
        workerId: String(workers[0].id),
        ward: workers[0].ward || prev.ward,
      }));
    }
  }, [workers, form.workerId]);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.workerId) return;
    onCreateTask({
      workerId: Number(form.workerId),
      ward: form.ward.trim(),
      schedule: form.schedule.trim(),
      target: form.target.trim(),
    });
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">
      <form
        onSubmit={handleSubmit}
        className="lg:col-span-4 bg-white rounded-2xl border border-stone-200/90 p-6 shadow-[0_1px_2px_rgba(28,25,23,0.03)] space-y-4 h-fit"
      >
        <div>
          <h2 className="text-base font-bold text-stone-900">
            Assign Monthly Target &amp; Route
          </h2>
          <p className="text-xs text-stone-500 mt-1 leading-relaxed">
            Publish shifts and house targets directly to a Green Army worker.
          </p>
        </div>

        <Field label="Green Army Worker">
          {workers.length === 0 ? (
            <p className="text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded-xl px-3.5 py-2.5">
              Add a worker in the &quot;Add Worker&quot; tab first before assigning tasks.
            </p>
          ) : (
            <select
              required
              value={form.workerId}
              onChange={(e) => setForm({ ...form, workerId: e.target.value })}
              className={inputCls}
            >
              {workers.map((w) => (
                <option key={w.id} value={w.id}>
                  {w.name} ({w.ward})
                </option>
              ))}
            </select>
          )}
        </Field>

        <Field label="Ward">
          <input
            required
            value={form.ward}
            onChange={(e) => setForm({ ...form, ward: e.target.value })}
            placeholder="Ward (e.g., Ward 4)"
            className={inputCls}
          />
        </Field>

        <Field label="Date & Shift">
          <input
            required
            value={form.schedule}
            onChange={(e) => setForm({ ...form, schedule: e.target.value })}
            placeholder="e.g., Dec 22, 9:00 AM - 1:00 PM"
            className={inputCls}
          />
        </Field>

        <Field label="Target">
          <input
            required
            value={form.target}
            onChange={(e) => setForm({ ...form, target: e.target.value })}
            placeholder="e.g., 250 houses by the 18th"
            className={inputCls}
          />
        </Field>

        <button
          type="submit"
          disabled={workers.length === 0}
          className={`${primaryBtnCls} w-full`}
        >
          <Send className="w-4 h-4" />
          Publish Task
        </button>
      </form>

      <div className="lg:col-span-8 bg-white rounded-2xl border border-stone-200/90 shadow-[0_1px_2px_rgba(28,25,23,0.03)] flex flex-col min-h-[420px]">
        <div className="px-6 py-5 border-b border-stone-100">
          <h2 className="text-base font-bold text-stone-900">Published Tasks</h2>
        </div>

        {tasks.length === 0 ? (
          <div className="flex-1 flex items-center justify-center">
            <EmptyState
              icon={CalendarDays}
              title="No tasks published yet"
              description="Published worker schedules and targets will appear here."
            />
          </div>
        ) : (
          <div className="divide-y divide-stone-100">
            {tasks.map((t) => (
              <div
                key={t.id}
                className="px-6 py-4 flex flex-wrap items-center justify-between gap-3 hover:bg-stone-50/60 transition-colors"
              >
                <div>
                  <div className="font-semibold text-stone-900">
                    {t.worker} <span className="text-stone-300 font-normal mx-1">•</span>{" "}
                    <span className="text-teal-700">{t.ward}</span>
                  </div>
                  <div className="text-xs text-stone-500 mt-0.5">{t.schedule}</div>
                </div>
                <span className="px-3 py-1 rounded-full bg-teal-50 text-teal-800 ring-1 ring-teal-200 text-xs font-semibold">
                  {t.target}
                </span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
