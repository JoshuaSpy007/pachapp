import React from "react";
import { Building2, UserCheck, AlertOctagon, Scale } from "lucide-react";
import { StatCard } from "../../components/ui";

export default function DistrictOverviewTab({
  localBodiesCount = 0,
  activeOfficersCount = 0,
  openEscalationsCount = 0,
  totalDistrictPlasticKg = 0,
}) {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4 sm:gap-5">
      <StatCard
        label="Local Bodies"
        value={localBodiesCount}
        sub="Grama Panchayats / Municipalities"
        icon={Building2}
        tone="emerald"
      />
      <StatCard
        label="IT Officers Assigned"
        value={activeOfficersCount}
        sub="Active local-body logins"
        icon={UserCheck}
        tone="sky"
      />
      <StatCard
        label="Open Escalations"
        value={openEscalationsCount}
        sub="Forwarded from IT Officers"
        icon={AlertOctagon}
        tone={openEscalationsCount > 0 ? "amber" : "emerald"}
      />
      <StatCard
        label="District Plastic Volume"
        value={`${totalDistrictPlasticKg} kg`}
        sub="Approved collections"
        icon={Scale}
        tone="emerald"
      />
    </div>
  );
}
