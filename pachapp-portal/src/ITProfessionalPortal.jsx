import React, { useCallback, useEffect, useState } from "react";
import {
  LayoutGrid,
  Home,
  ShieldCheck,
  CalendarDays,
  AlertTriangle,
  Users,
  UserPlus,
  FileText,
  Download,
} from "lucide-react";

import { portalApi } from "./api/client";
import { downloadCsv } from "./utils/exportCsv";
import PortalLayout from "./components/PortalLayout";
import { secondaryBtnCls } from "./components/ui";
import OverviewTab from "./tabs/it-professional/OverviewTab";
import HouseholdApprovalsTab from "./tabs/it-professional/HouseholdApprovalsTab";
import VerificationQueueTab from "./tabs/it-professional/VerificationQueueTab";
import TaskCalendarTab from "./tabs/it-professional/TaskCalendarTab";
import PlasticWarningsTab from "./tabs/it-professional/PlasticWarningsTab";
import WorkersLeaderboardTab from "./tabs/it-professional/WorkersLeaderboardTab";
import AddWorkerTab from "./tabs/it-professional/AddWorkerTab";
import ReportsIssuesTab from "./tabs/it-professional/ReportsIssuesTab";

const TABS = [
  { id: "overview", label: "Overview", icon: LayoutGrid, subtitle: "Control Room Dashboard" },
  { id: "approvals", label: "Household Approvals", icon: Home, subtitle: "QR activation queue" },
  { id: "verification", label: "Verification Queue", icon: ShieldCheck, subtitle: "Manual pickup audit" },
  { id: "tasks", label: "Task & Calendar", icon: CalendarDays, subtitle: "Shift scheduling & route targets" },
  { id: "warnings", label: "Plastic Warnings", icon: AlertTriangle, subtitle: "Ward plastic limit alerts" },
  { id: "workers", label: "Workers & Leaderboard", icon: Users, subtitle: "Green Army performance" },
  { id: "add-worker", label: "Add Worker", icon: UserPlus, subtitle: "Onboard Green Army personnel" },
  { id: "reports", label: "Reports & Issues", icon: FileText, subtitle: "Exports & district escalations" },
];

export default function ITProfessionalPortal({ currentUser, onLogout }) {
  const [activeTab, setActiveTab] = useState("overview");
  const [toast, setToast] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [searchQuery, setSearchQuery] = useState("");

  const [overview, setOverview] = useState(null);
  const [houses, setHouses] = useState([]);
  const [flags, setFlags] = useState([]);
  const [workers, setWorkers] = useState([]);
  const [warnings, setWarnings] = useState([]);
  const [tasks, setTasks] = useState([]);
  const [issues, setIssues] = useState([]);

  const scopeLabel = currentUser?.scope || "Meppadi Grama Panchayat";
  const currentTabMeta = TABS.find((t) => t.id === activeTab);

  const notify = (msg) => {
    setToast(msg);
    setTimeout(() => setToast(""), 3200);
  };

  const loadAll = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [ov, hh, vq, wk, wn, tk, iss] = await Promise.all([
        portalApi.itOverview(),
        portalApi.listHouseholds(),
        portalApi.listVerificationQueue(),
        portalApi.listWorkers(),
        portalApi.listPlasticWarnings(),
        portalApi.listTasks(),
        portalApi.listIssues(),
      ]);
      setOverview(ov);
      setHouses(hh);
      setFlags(vq);
      setWorkers(wk);
      setWarnings(wn);
      setTasks(tk);
      setIssues(iss);
    } catch (err) {
      setError(err.message || "Failed to load portal data from backend.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadAll();
  }, [loadAll]);

  const handleApproveHouse = async (houseId) => {
    try {
      const updated = await portalApi.approveHousehold(houseId);
      setHouses((prev) => prev.map((h) => (h.id === houseId ? updated : h)));
      const ov = await portalApi.itOverview();
      setOverview(ov);
      notify(`Approved ${updated.houseCode} and activated QR ${updated.qr}.`);
    } catch (err) {
      notify(err.message || "Failed to approve household.");
    }
  };

  const handleResolveFlag = async (pickupId, decision) => {
    try {
      await portalApi.reviewPickup(pickupId, decision);
      setFlags((prev) => prev.filter((f) => f.id !== pickupId));
      const [ov, wk, wn] = await Promise.all([
        portalApi.itOverview(),
        portalApi.listWorkers(),
        portalApi.listPlasticWarnings(),
      ]);
      setOverview(ov);
      setWorkers(wk);
      setWarnings(wn);
      notify(`Pickup PKP-${pickupId} marked as ${decision}.`);
    } catch (err) {
      notify(err.message || "Failed to review pickup.");
    }
  };

  const handleCreateTask = async (taskForm) => {
    try {
      const created = await portalApi.createTask(taskForm);
      setTasks((prev) => [created, ...prev]);
      notify(`Assigned task to ${created.worker}.`);
    } catch (err) {
      notify(err.message || "Failed to publish task.");
    }
  };

  const handleSendWarning = async (householdId) => {
    try {
      const updated = await portalApi.sendPlasticWarning(householdId);
      setWarnings((prev) => prev.map((w) => (w.id === householdId ? updated : w)));
      notify(`Plastic warning notification sent to ${updated.owner}.`);
    } catch (err) {
      notify(err.message || "Failed to send plastic warning.");
    }
  };

  const handleAddWorker = async (workerPayload) => {
    try {
      const created = await portalApi.createWorker(workerPayload);
      setWorkers((prev) => [...prev, created]);
      notify(`Added ${created.name} (${created.code}) to Green Army.`);
      setActiveTab("workers");
    } catch (err) {
      notify(err.message || "Failed to add worker.");
    }
  };

  const handleEscalate = async (issue) => {
    if (!issue.ticketId) return;
    try {
      const esc = await portalApi.escalateTicket(issue.ticketId);
      setIssues((prev) =>
        prev.map((i) =>
          i.id === issue.id ? { ...i, escalated: true, escalationCode: esc.code } : i
        )
      );
      notify(`Escalated ${issue.id} to District Admin (${esc.code}).`);
    } catch (err) {
      notify(err.message || "Failed to escalate issue.");
    }
  };

  const handleRaiseDirectEscalation = async ({ type, summary }) => {
    try {
      await portalApi.createDirectEscalation({ type, summary });
      const refreshed = await portalApi.listIssues();
      setIssues(refreshed);
      notify(`Escalated "${summary}" to District Admin.`);
    } catch (err) {
      notify(err.message || "Failed to raise escalation.");
    }
  };

  const handleExportCsv = () => {
    downloadCsv(
      `${scopeLabel.toLowerCase().replace(/\s+/g, "-")}-report.csv`,
      ["Worker Code", "Worker", "Email", "Ward", "Houses Completed", "Approved Kg", "Bonuses (INR)", "Manual Edits"],
      workers.map((w) => [w.code, w.name, w.email || "", w.ward, w.houses, w.kg, w.bonuses, w.edits])
    );
    notify("Downloaded worker report CSV.");
  };

  const handleExportHousesCsv = () => {
    downloadCsv(
      `${scopeLabel.toLowerCase().replace(/\s+/g, "-")}-households.csv`,
      ["House Code", "Owner", "Ward", "Locality", "Status", "QR"],
      houses.map((h) => [h.houseCode, h.owner, h.ward, h.locality || "", h.status, h.qr || ""])
    );
    notify("Downloaded households CSV.");
  };

  const pendingCount = overview?.pendingCount ?? houses.filter((h) => h.status === "PENDING").length;
  const flagCount = overview?.flagCount ?? flags.length;
  const warningCount = overview?.warningCount ?? warnings.length;
  const topWorker = overview?.topWorker ?? null;

  const headerActions =
    activeTab === "overview" ? (
      <button onClick={handleExportCsv} className={secondaryBtnCls}>
        <Download className="w-3.5 h-3.5 text-stone-500" />
        Export Report
      </button>
    ) : activeTab === "approvals" ? (
      <button onClick={handleExportHousesCsv} className={secondaryBtnCls}>
        <Download className="w-3.5 h-3.5 text-stone-500" />
        Export List
      </button>
    ) : null;

  return (
    <PortalLayout
      currentUser={currentUser}
      onLogout={onLogout}
      deskLabel={scopeLabel.replace("Grama Panchayat", "Control Room")}
      roleLabel="IT Officer"
      scopeLabel={scopeLabel}
      pageSubtitle={currentTabMeta?.subtitle}
      headerActions={headerActions}
      tabs={TABS}
      activeTab={activeTab}
      onSelectTab={setActiveTab}
      badges={{
        approvals: pendingCount,
        verification: flagCount,
        warnings: warningCount,
      }}
      loading={loading}
      error={error}
      toast={toast}
      onRefresh={loadAll}
      searchQuery={searchQuery}
      onSearchChange={setSearchQuery}
    >
      {activeTab === "overview" && (
        <OverviewTab
          scopeLabel={scopeLabel}
          todayPickups={overview?.todayPickups ?? 0}
          yesterdayKg={overview?.yesterdayKg ?? 0}
          pendingCount={pendingCount}
          flagCount={flagCount}
          warningCount={warningCount}
          topWorker={topWorker}
          workers={workers}
        />
      )}
      {activeTab === "approvals" && (
        <HouseholdApprovalsTab
          houses={houses}
          onApproveHouse={handleApproveHouse}
        />
      )}
      {activeTab === "verification" && (
        <VerificationQueueTab
          flags={flags}
          onResolveFlag={handleResolveFlag}
        />
      )}
      {activeTab === "tasks" && (
        <TaskCalendarTab
          workers={workers}
          tasks={tasks}
          onCreateTask={handleCreateTask}
        />
      )}
      {activeTab === "warnings" && (
        <PlasticWarningsTab
          warnings={warnings}
          onSendWarning={handleSendWarning}
        />
      )}
      {activeTab === "workers" && (
        <WorkersLeaderboardTab workers={workers} />
      )}
      {activeTab === "add-worker" && (
        <AddWorkerTab onAddWorker={handleAddWorker} />
      )}
      {activeTab === "reports" && (
        <ReportsIssuesTab
          issues={issues}
          onEscalate={handleEscalate}
          onRaiseDirectEscalation={handleRaiseDirectEscalation}
          onExportCsv={handleExportCsv}
        />
      )}
    </PortalLayout>
  );
}
