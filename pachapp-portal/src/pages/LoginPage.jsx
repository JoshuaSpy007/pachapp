import React, { useState } from "react";
import {
  Leaf,
  User,
  Lock,
  Eye,
  EyeOff,
  ArrowRight,
  ShieldCheck,
  QrCode,
  BarChart3,
  AlertCircle,
} from "lucide-react";
import { portalApi, setToken } from "../api/client";

const HIGHLIGHTS = [
  {
    icon: QrCode,
    title: "Household & QR Management",
    text: "Verify registrations, activate House QR codes, and sync with the mobile app.",
  },
  {
    icon: ShieldCheck,
    title: "Transparent Verification",
    text: "Review flagged pickups, award reward tokens, and track plastic limits.",
  },
  {
    icon: BarChart3,
    title: "Statewide Escalations",
    text: "Coordinate seamlessly across local bodies, 14 districts, and state desk.",
  },
];

export default function LoginPage({ onLogin, error: externalError }) {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSubmitting(true);
    try {
      const res = await portalApi.login(username.trim(), password);
      setToken(res.token);
      onLogin(res.user);
    } catch (err) {
      setError(err.message || "Invalid username or password.");
    } finally {
      setSubmitting(false);
    }
  };

  const displayError = error || externalError;

  return (
    <div className="min-h-screen bg-slate-50 grid grid-cols-1 lg:grid-cols-12">
      {/* Left Brand Hero Panel */}
      <div className="hidden lg:flex lg:col-span-6 xl:col-span-7 relative bg-gradient-to-br from-[#0b3d25] via-[#0f5132] to-[#166534] text-white p-12 xl:p-16 flex-col justify-between overflow-hidden">
        <div className="absolute inset-0 bg-grid-pattern opacity-40" />
        <div className="absolute -top-24 -right-24 w-96 h-96 rounded-full bg-emerald-400/20 blur-3xl" />
        <div className="absolute -bottom-32 -left-24 w-96 h-96 rounded-full bg-teal-300/15 blur-3xl" />

        <div className="relative z-10 flex items-center gap-3">
          <div className="w-11 h-11 rounded-2xl bg-white/15 backdrop-blur-sm ring-1 ring-white/25 flex items-center justify-center">
            <Leaf className="w-6 h-6 text-emerald-200" />
          </div>
          <div>
            <div className="text-lg font-bold tracking-tight">Pachapp</div>
            <div className="text-xs text-emerald-200/90 font-medium">
              Clean Kerala Command Portal
            </div>
          </div>
        </div>

        <div className="relative z-10 max-w-xl space-y-8">
          <div>
            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-white/10 ring-1 ring-white/20 text-xs font-semibold text-emerald-100 mb-5">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-300" />
              Waste Governance Platform
            </span>
            <h1 className="text-4xl xl:text-[2.75rem] font-extrabold leading-[1.12] tracking-tight">
              Smarter waste collection across every ward in Kerala.
            </h1>
            <p className="text-base text-emerald-100/85 mt-4 leading-relaxed">
              Manage household approvals, Green Army worker schedules, AI pickup verification, and district escalations from one unified portal.
            </p>
          </div>

          <div className="space-y-4">
            {HIGHLIGHTS.map(({ icon: Icon, title, text }) => (
              <div
                key={title}
                className="flex items-start gap-3.5 p-3.5 rounded-2xl bg-white/8 backdrop-blur-sm ring-1 ring-white/12"
              >
                <div className="w-9 h-9 rounded-xl bg-emerald-400/20 text-emerald-200 flex items-center justify-center shrink-0">
                  <Icon className="w-4.5 h-4.5" />
                </div>
                <div>
                  <div className="text-sm font-semibold text-white">{title}</div>
                  <div className="text-xs text-emerald-100/75 mt-0.5 leading-relaxed">
                    {text}
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="relative z-10 text-xs text-emerald-200/70">
          Authorized Personnel Only • IT Officers, District Admins &amp; State Desk
        </div>
      </div>

      {/* Right Sign-in Form */}
      <div className="lg:col-span-6 xl:col-span-5 flex items-center justify-center p-6 sm:p-10">
        <div className="w-full max-w-md animate-fade-up">
          {/* Mobile Brand Header */}
          <div className="lg:hidden flex items-center justify-center gap-2.5 mb-8">
            <div className="w-10 h-10 rounded-2xl bg-emerald-700 text-white flex items-center justify-center shadow-sm">
              <Leaf className="w-5 h-5" />
            </div>
            <div>
              <div className="text-lg font-bold text-slate-900 leading-none">
                Pachapp
              </div>
              <div className="text-[11px] text-slate-500 font-medium mt-0.5">
                Administration Portal
              </div>
            </div>
          </div>

          <div className="bg-white border border-slate-200/80 rounded-3xl shadow-[0_12px_40px_rgba(15,23,42,0.06)] p-8 sm:p-9">
            <div className="mb-7">
              <h2 className="text-2xl font-bold text-slate-900">
                Welcome back
              </h2>
              <p className="text-sm text-slate-500 mt-1.5">
                Sign in with your assigned portal username to continue.
              </p>
            </div>

            <form onSubmit={handleSubmit} className="space-y-5">
              <div className="space-y-1.5">
                <label
                  htmlFor="username"
                  className="block text-xs font-semibold uppercase tracking-wider text-slate-600"
                >
                  Username
                </label>
                <div className="relative">
                  <User className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
                  <input
                    id="username"
                    type="text"
                    required
                    autoComplete="username"
                    placeholder="e.g., it.meppadi"
                    value={username}
                    onChange={(e) => setUsername(e.target.value)}
                    className="w-full border border-slate-300 bg-slate-50/50 rounded-xl pl-10 pr-3.5 py-2.5 text-sm text-slate-900 placeholder:text-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-emerald-600/25 focus:border-emerald-600 transition"
                  />
                </div>
              </div>

              <div className="space-y-1.5">
                <label
                  htmlFor="password"
                  className="block text-xs font-semibold uppercase tracking-wider text-slate-600"
                >
                  Password
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
                  <input
                    id="password"
                    type={showPassword ? "text" : "password"}
                    required
                    autoComplete="current-password"
                    placeholder="Enter your password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    className="w-full border border-slate-300 bg-slate-50/50 rounded-xl pl-10 pr-10 py-2.5 text-sm text-slate-900 placeholder:text-slate-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-emerald-600/25 focus:border-emerald-600 transition"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((v) => !v)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 transition cursor-pointer"
                    aria-label={showPassword ? "Hide password" : "Show password"}
                  >
                    {showPassword ? (
                      <EyeOff className="w-4 h-4" />
                    ) : (
                      <Eye className="w-4 h-4" />
                    )}
                  </button>
                </div>
              </div>

              {displayError && (
                <div className="flex items-start gap-2 text-sm text-rose-700 bg-rose-50 border border-rose-200 rounded-xl px-3.5 py-2.5">
                  <AlertCircle className="w-4 h-4 mt-0.5 shrink-0" />
                  <span>{displayError}</span>
                </div>
              )}

              <button
                type="submit"
                disabled={submitting}
                className="w-full inline-flex items-center justify-center gap-2 bg-emerald-700 hover:bg-emerald-800 active:bg-emerald-900 disabled:opacity-60 text-white font-semibold text-sm py-3 rounded-xl shadow-sm hover:shadow-md transition cursor-pointer"
              >
                {submitting ? (
                  "Signing in..."
                ) : (
                  <>
                    Sign In
                    <ArrowRight className="w-4 h-4" />
                  </>
                )}
              </button>
            </form>
          </div>

          <p className="text-center text-xs text-slate-400 mt-6">
            Secured with JWT authentication • Pachapp Household Platform
          </p>
        </div>
      </div>
    </div>
  );
}
