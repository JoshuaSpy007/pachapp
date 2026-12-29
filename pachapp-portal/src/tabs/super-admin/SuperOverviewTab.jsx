import React from "react";
import { Map, ShieldCheck, AlertOctagon, Scale } from "lucide-react";
import { StatCard } from "../../components/ui";

export default function SuperOverviewTab({
  districtsCount = 14,
  districtAdminsCount = 0,
  openEscalationsCount = 0,
  totalStatePlasticKg = 0,
}) {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4 sm:gap-5">
      <StatCard
        label="Districts in Scope"
        value={districtsCount}
        sub="Kerala state coverage"
        icon={Map}
        tone="emerald"
      />
      <StatCard
        label="District Admins"
        value={districtAdminsCount}
        sub="Active admin accounts"
        icon={ShieldCheck}
        tone="sky"
      />
      <StatCard
        label="Open Escalations"
        value={openEscalationsCount}
        sub="Across all 14 districts"
        icon={AlertOctagon}
        tone={openEscalationsCount > 0 ? "amber" : "emerald"}
      />
      <StatCard
        label="State Plastic Volume"
        value={`${totalStatePlasticKg} kg`}
        sub="Approved collections"
        icon={Scale}
        tone="emerald"
      />
    </div>
  );
}
