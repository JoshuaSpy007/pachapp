import React, { useCallback, useEffect, useState } from "react";
import {
  LayoutDashboard,
  Building2,
  AlertOctagon,
  FileSpreadsheet,
} from "lucide-react";
import { portalApi } from "./api/client";
import { downloadCsv } from "./utils/exportCsv";
import PortalLayout from "./components/PortalLayout";
import DistrictOverviewTab from "./tabs/district-admin/DistrictOverviewTab";
import LocalBodiesTab from "./tabs/district-admin/LocalBodiesTab";
import EscalationsTab from "./tabs/district-admin/EscalationsTab";
import DistrictReportsTab from "./tabs/district-admin/DistrictReportsTab";

const TABS = [
  { id: "overview", label: "Overview", icon: LayoutDashboard },
  { id: "local-bodies", label: "Local Bodies & Officers", icon: Building2 },
  { id: "escalations", label: "Escalations", icon: AlertOctagon },
  { id: "reports", label: "Reports", icon: FileSpreadsheet },
];

export default function DistrictAdminPortal({ currentUser, onLogout }) {
  const [activeTab, setActiveTab] = useState("overview");
  const [overview, setOverview] = useState(null);
  const [localBodies, setLocalBodies] = useState([]);
  const [escalations, setEscalations] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [toast, setToast] = useState("");

  const scopeLabel = currentUser?.scope || "District";

  const notify = (msg) => {
    setToast(msg);
    setTimeout(() => setToast(""), 3200);
  };

  const loadAll = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [ov, lbs, escs] = await Promise.all([
        portalApi.districtOverview(),
        portalApi.listLocalBodies(),
        portalApi.listDistrictEscalations(),
      ]);
      setOverview(ov);
      setLocalBodies(lbs);
      setEscalations(escs);
    } catch (err) {
      setError(err.message || "Failed to load district data from backend.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadAll();
  }, [loadAll]);

  const handleAddLocalBody = async (entry) => {
    try {
      const created = await portalApi.createLocalBody(entry);
      setLocalBodies((prev) => [created, ...prev]);
      const ov = await portalApi.districtOverview();
      setOverview(ov);
      notify(`Added ${created.name} & created IT officer @${created.officerUsername}.`);
    } catch (err) {
      notify(err.message || "Failed to add local body.");
    }
  };

  const handleResolveEscalation = async (id) => {
    try {
      const updated = await portalApi.resolveDistrictEscalation(id);
      setEscalations((prev) => prev.map((e) => (e.id === id ? updated : e)));
      const ov = await portalApi.districtOverview();
      setOverview(ov);
      notify(`Escalation ${updated.code} marked as resolved.`);
    } catch (err) {
      notify(err.message || "Failed to resolve escalation.");
    }
  };

  const handleExportCsv = () => {
    downloadCsv(
      `${scopeLabel.toLowerCase().replace(/\s+/g, "-")}-local-bodies.csv`,
      ["ID", "Code", "Name", "Type", "IT Officer", "Username", "Status"],
      localBodies.map((lb) => [
        lb.id,
        lb.code,
        lb.name,
        lb.type,
        lb.officerName,
        lb.officerUsername,
        lb.status,
      ])
    );
    notify("Downloaded district CSV report.");
  };

  const openEscalationsCount =
    overview?.openEscalationsCount ??
    escalations.filter((e) => e.status !== "RESOLVED").length;

  return (
    <PortalLayout
      currentUser={currentUser}
      onLogout={onLogout}
      deskLabel={`${scopeLabel} Desk`}
      roleLabel="District Admin"
      scopeLabel={scopeLabel}
      pageSubtitle="District monitoring & escalations"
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
        <DistrictOverviewTab
          localBodiesCount={overview?.localBodiesCount ?? localBodies.length}
          activeOfficersCount={
            overview?.activeOfficersCount ??
            localBodies.filter((l) => l.officerUsername).length
          }
          openEscalationsCount={openEscalationsCount}
          totalDistrictPlasticKg={overview?.totalDistrictPlasticKg ?? 0}
        />
      )}
      {activeTab === "local-bodies" && (
        <LocalBodiesTab
          districtScope={scopeLabel}
          localBodies={localBodies}
          onAddLocalBody={handleAddLocalBody}
        />
      )}
      {activeTab === "escalations" && (
        <EscalationsTab
          escalations={escalations}
          onResolveEscalation={handleResolveEscalation}
        />
      )}
      {activeTab === "reports" && (
        <DistrictReportsTab onExportCsv={handleExportCsv} />
      )}
    </PortalLayout>
  );
}
