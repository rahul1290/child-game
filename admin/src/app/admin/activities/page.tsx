'use client';

import { DashboardShell } from '@/components/ui/DashboardShell';
import { ActivityBankView } from '@/components/activities/ActivityBankView';

export default function AdminActivitiesPage() {
  return (
    <DashboardShell
      role="admin"
      title="Toddler Activity Management"
      subtitle="Create, review, approve, and publish interactive activities across all 6 Learning Worlds"
    >
      <ActivityBankView role="admin" />
    </DashboardShell>
  );
}
