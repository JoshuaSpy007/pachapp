import React, { useState } from "react";
import {
  Leaf,
  Search,
  Bell,
  RefreshCw,
  Settings,
  CheckCircle2,
  AlertCircle,
  Menu,
  X,
} from "lucide-react";

function getInitials(name = "") {
  return (
    name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((p) => p[0]?.toUpperCase())
      .join("") || "PA"
  );
}

export default function PortalLayout({
  currentUser,
  onLogout,
  deskLabel,
  roleLabel,
  scopeLabel,
  pageSubtitle,
  headerActions,
  tabs,
  activeTab,
  onSelectTab,
  badges = {},
  loading,
  error,
  toast,
  onRefresh,
  searchQuery = "",
  onSearchChange,
  children,
}) {
  const [mobileOpen, setMobileOpen] = useState(false);
  const currentTab = tabs.find((t) => t.id === activeTab);
  const dateLabel = new Date().toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
    year: "numeric",
  });
  const totalBadges = Object.values(badges).reduce(
    (sum, v) => sum + (typeof v === "number" ? v : 0),
    0
  );

  return (
    <div className="min-h-screen bg-[#f6f7f4] text-stone-900 flex">
      {/* Slim Dark Espresso Icon Rail (Desktop) */}
      <aside className="hidden lg:flex w-[64px] bg-[#1d1a17] text-stone-300 flex-col items-center py-4 shrink-0 sticky top-0 h-screen z-40">
        <button
          onClick={() => onSelectTab(tabs[0]?.id)}
          title="Pachapp"
          className="w-10 h-10 rounded-xl flex items-center justify-center text-emerald-400 hover:bg-white/5 mb-6 cursor-pointer"
        >
          <Leaf className="w-6 h-6" />
        </button>

        <nav className="flex-1 flex flex-col items-center gap-2 w-full px-2">
          {tabs.map((tab) => {
            const Icon = tab.icon;
            const active = activeTab === tab.id;
            const badge = badges[tab.id];
            return (
              <button
                key={tab.id}
                onClick={() => onSelectTab(tab.id)}
                title={tab.label}
                aria-label={tab.label}
                className={`relative w-10 h-10 rounded-xl flex items-center justify-center transition-all cursor-pointer ${
                  active
                    ? "bg-[#0f766e] text-white shadow-sm"
                    : "text-stone-400 hover:text-white hover:bg-white/10"
                }`}
              >
                <Icon className="w-[19px] h-[19px]" />
                {typeof badge === "number" && badge > 0 && (
                  <span className="absolute -top-0.5 -right-0.5 min-w-[16px] h-4 px-1 rounded-full bg-amber-500 text-white text-[9px] font-bold flex items-center justify-center">
                    {badge > 9 ? "9+" : badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        <div className="flex flex-col items-center gap-3 pt-4 border-t border-white/10 w-full px-2">
          <button
            title="Settings"
            className="w-9 h-9 rounded-xl flex items-center justify-center text-stone-400 hover:text-white hover:bg-white/10 transition cursor-pointer"
          >
            <Settings className="w-[18px] h-[18px]" />
          </button>
          <div
            title={currentUser?.name || "User"}
            className="w-8 h-8 rounded-full bg-teal-700 text-white text-[11px] font-bold flex items-center justify-center ring-2 ring-white/15"
          >
            {getInitials(currentUser?.name)}
          </div>
        </div>
      </aside>

      {/* Mobile Drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden flex">
          <div
            className="fixed inset-0 bg-stone-950/50 backdrop-blur-[1px]"
            onClick={() => setMobileOpen(false)}
          />
          <aside className="relative z-10 w-72 max-w-[85vw] bg-[#1d1a17] text-stone-200 h-full shadow-2xl flex flex-col p-4">
            <div className="flex items-center justify-between mb-6 px-1">
              <div className="flex items-center gap-2.5">
                <Leaf className="w-6 h-6 text-emerald-400" />
                <span className="font-bold text-white text-base">Pachapp</span>
              </div>
              <button
                onClick={() => setMobileOpen(false)}
                className="p-1.5 rounded-lg text-stone-400 hover:bg-white/10"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
            <nav className="flex-1 space-y-1">
              {tabs.map((tab) => {
                const Icon = tab.icon;
                const active = activeTab === tab.id;
                const badge = badges[tab.id];
                return (
                  <button
                    key={tab.id}
                    onClick={() => {
                      onSelectTab(tab.id);
                      setMobileOpen(false);
                    }}
                    className={`w-full flex items-center justify-between px-3 py-2.5 rounded-xl text-sm font-medium transition cursor-pointer ${
                      active
                        ? "bg-[#0f766e] text-white"
                        : "text-stone-300 hover:bg-white/10"
                    }`}
                  >
                    <span className="flex items-center gap-2.5">
                      <Icon className="w-4 h-4" />
                      {tab.label}
                    </span>
                    {typeof badge === "number" && badge > 0 && (
                      <span className="px-2 py-0.5 rounded-full bg-amber-500 text-white text-[10px] font-bold">
                        {badge}
                      </span>
                    )}
                  </button>
                );
              })}
            </nav>
          </aside>
        </div>
      )}

      {/* Right Workspace Column */}
      <div className="flex-1 min-w-0 flex flex-col">
        {/* Crisp White Top Header Bar */}
        <header className="sticky top-0 z-30 h-16 bg-white border-b border-stone-200/80 px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <button
              onClick={() => setMobileOpen(true)}
              className="lg:hidden p-2 rounded-xl border border-stone-200 text-stone-700 hover:bg-stone-50"
              aria-label="Open menu"
            >
              <Menu className="w-5 h-5" />
            </button>
            <div className="flex items-center gap-2">
              <Leaf className="w-5 h-5 text-[#0f766e] shrink-0" />
              <span className="font-bold text-stone-900 text-[15px] tracking-tight">
                Pachapp
              </span>
            </div>
            <span className="hidden sm:inline text-stone-300">•</span>
            <div className="hidden sm:flex flex-col leading-tight min-w-0">
              <span className="text-xs font-semibold text-stone-800 truncate">
                {deskLabel}
              </span>
              <span className="inline-flex w-fit items-center px-1.5 py-0.5 mt-0.5 rounded bg-stone-100 text-[10px] font-semibold text-stone-600">
                {roleLabel}
              </span>
            </div>
          </div>

          {/* Centered Search Bar */}
          <div className="hidden md:flex items-center flex-1 max-w-md mx-4">
            <div className="relative w-full">
              <Search className="w-4 h-4 text-stone-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
              <input
                type="text"
                value={searchQuery}
                onChange={(e) => onSearchChange?.(e.target.value)}
                placeholder="Search wards, workers, records..."
                className="w-full h-9 pl-9 pr-12 rounded-xl border border-stone-200 bg-stone-50/70 text-xs text-stone-800 placeholder:text-stone-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-teal-700/15 focus:border-teal-700 transition"
              />
              <span className="absolute right-2.5 top-1/2 -translate-y-1/2 px-1.5 py-0.5 rounded border border-stone-200 bg-white text-[10px] font-medium text-stone-400">
                ⌘ K
              </span>
            </div>
          </div>

          {/* Right Status + Profile */}
          <div className="flex items-center gap-2.5 sm:gap-3.5 shrink-0">
            <span className="hidden sm:inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-[11px] font-semibold border border-emerald-100">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-500" />
              Live Sync Active
            </span>

            <button
              title="Notifications"
              className="relative p-2 rounded-xl text-stone-500 hover:bg-stone-100 transition cursor-pointer"
            >
              <Bell className="w-[18px] h-[18px]" />
              {totalBadges > 0 && (
                <span className="absolute top-1.5 right-1.5 w-2 h-2 rounded-full bg-amber-500 ring-2 ring-white" />
              )}
            </button>

            <div className="hidden md:flex items-center gap-2.5 pl-1">
              <div className="text-right leading-tight">
                <div className="text-xs font-semibold text-stone-900 max-w-[140px] truncate">
                  {currentUser?.name || "Officer"}
                </div>
                <div className="text-[11px] text-stone-500">{roleLabel}</div>
              </div>
              <div className="w-8 h-8 rounded-full bg-[#0f766e] text-white text-xs font-bold flex items-center justify-center shrink-0">
                {getInitials(currentUser?.name)}
              </div>
            </div>

            {onLogout && (
              <button
                onClick={onLogout}
                className="px-3 py-1.5 rounded-xl border border-stone-200 bg-white hover:bg-stone-50 text-xs font-semibold text-stone-700 transition cursor-pointer"
              >
                Log out
              </button>
            )}
          </div>
        </header>

        {/* Main Content Canvas */}
        <main className="flex-1 w-full max-w-[1380px] mx-auto px-4 sm:px-6 lg:px-8 py-7 space-y-6">
          {toast && (
            <div className="fixed bottom-5 right-5 z-50 flex items-center gap-2.5 bg-stone-900 text-white text-sm font-medium px-4 py-3 rounded-xl shadow-xl animate-fade-up">
              <CheckCircle2 className="w-4 h-4 text-emerald-400 shrink-0" />
              <span>{toast}</span>
            </div>
          )}

          {/* Page Title Row */}
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div>
              <h1 className="text-2xl sm:text-[1.85rem] font-extrabold text-stone-900 leading-tight">
                {currentTab?.label}
              </h1>
              <p className="text-sm text-stone-500 mt-1">
                {dateLabel} • {scopeLabel}
                {pageSubtitle ? ` • ${pageSubtitle}` : ""}
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-2.5">
              <button
                onClick={onRefresh}
                disabled={loading}
                className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl border border-stone-200 bg-white text-xs font-semibold text-stone-700 shadow-[0_1px_2px_rgba(28,25,23,0.03)] hover:bg-stone-50 disabled:opacity-50 transition cursor-pointer"
              >
                <RefreshCw
                  className={`w-3.5 h-3.5 ${
                    loading ? "animate-spin text-teal-700" : "text-stone-500"
                  }`}
                />
                {loading ? "Syncing..." : "Refresh"}
              </button>
              {headerActions}
            </div>
          </div>

          {error && (
            <div className="flex items-start gap-2.5 p-4 rounded-xl bg-rose-50 border border-rose-200 text-rose-800 text-sm">
              <AlertCircle className="w-4 h-4 mt-0.5 shrink-0 text-rose-600" />
              <span>{error}</span>
            </div>
          )}

          <div key={activeTab} className="animate-fade-up">
            {children}
          </div>
        </main>
      </div>
    </div>
  );
}
