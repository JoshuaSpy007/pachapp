import React, { useCallback, useEffect, useState } from "react";
import {
  LayoutDashboard,
  ShieldCheck,
  AlertOctagon,
  FileSpreadsheet,
} from "lucide-react";
import { portalApi } from "./api/client";
import { downloadCsv } from "./utils/exportCsv";
import PortalLayout from "./components/PortalLayout";
import SuperOverviewTab from "./tabs/super-admin/SuperOverviewTab";
import DistrictAdminsTab from "./tabs/super-admin/DistrictAdminsTab";
import SuperEscalationsTab from "./tabs/super-admin/SuperEscalationsTab";
import SuperReportsTab from "./tabs/super-admin/SuperReportsTab";

const TABS = [
  { id: "overview", label: "State Overview", icon: LayoutDashboard },
  { id: "admins", label: "District Admins", icon: ShieldCheck },
  { id: "escalations", label: "Escalations", icon: AlertOctagon },
  { id: "reports", label: "Reports", icon: FileSpreadsheet },
];

export default function SuperAdminPortal({ currentUser, onLogout }) {
  const [activeTab, setActiveTab] = useState("overview");
  const [overview, setOverview] = useState(null);
  const [admins, setAdmins] = useState([]);
  const [escalations, setEscalations] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");

  const scopeLabel = currentUser?.scope || "All 14 Districts";

  const notify = (msg) => {
    setToast(msg);
    setTimeout(() => setToast(""), 3200);
  };

  const loadAll = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [ov, adm, escs] = await Promise.all([
        portalApi.superOverview(),
        portalApi.listDistrictAdmins(),
        portalApi.listSuperEscalations(),
      ]);
      setOverview(ov);
      setAdmins(adm);
      setEscalations(escs);
    } catch (err) {
      setError(err.message || "Failed to load statewide data from backend.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadAll();
  }, [loadAll]);

  const handleAddAdmin = async (entry) => {
    try {
      const created = await portalApi.createDistrictAdmin(entry);
      setAdmins((prev) => [created, ...prev]);
      const ov = await portalApi.superOverview();
      setOverview(ov);
      notify(`Assigned ${created.name} (@${created.username}) to ${created.district}.`);
    } catch (err) {
      notify(err.message || "Failed to create district admin.");
    }
  };

  const handleResolveEscalation = async (id) => {
    try {
      const updated = await portalApi.resolveSuperEscalation(id);
      setEscalations((prev) => prev.map((e) => (e.id === id ? updated : e)));
      const ov = await portalApi.superOverview();
      setOverview(ov);
      notify(`Escalation ${updated.code} marked as resolved.`);
    } catch (err) {
      notify(err.message || "Failed to resolve escalation.");
    }
  };

  const handleExportCsv = () => {
    downloadCsv(
      "kerala-district-admins.csv",
      ["Code", "District", "Name", "Username", "Status"],
      admins.map((a) => [a.code, a.district, a.name, a.username, a.status])
    );
    notify("Downloaded statewide CSV report.");
  };

  const openEscalationsCount =
    overview?.openEscalationsCount ??
    escalations.filter((e) => e.status !== "RESOLVED").length;

  return (
    <PortalLayout
      currentUser={currentUser}
      onLogout={onLogout}
      deskLabel="State Command Desk"
      roleLabel="Super Admin"
      scopeLabel={scopeLabel}
      pageSubtitle="Kerala statewide governance"
      tabs={TABS}
      activeTab={activeTab}
      onSelectTab={setActiveTab}
      badges={{ escalations: openEscalationsCount }}
      loading={loading}
      error={error}
      toast={toast}
      onRefresh={loadAll}
    >
      {activeTab === "overview" && (
        <SuperOverviewTab
          districtsCount={overview?.districtsCount ?? 14}
          districtAdminsCount={overview?.districtAdminsCount ?? admins.length}
          openEscalationsCount={openEscalationsCount}
          totalStatePlasticKg={overview?.totalStatePlasticKg ?? 0}
        />
      )}
      {activeTab === "admins" && (
        <DistrictAdminsTab admins={admins} onAddAdmin={handleAddAdmin} />
      )}
      {activeTab === "escalations" && (
        <SuperEscalationsTab
          escalations={escalations}
          onResolveEscalation={handleResolveEscalation}
        />
      )}
      {activeTab === "reports" && (
        <SuperReportsTab onExportCsv={handleExportCsv} />
      )}
    </PortalLayout>
  );
}
