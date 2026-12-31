'use client';

import { DashboardShell } from '@/components/ui/DashboardShell';
import { ActivityBankView } from '@/components/activities/ActivityBankView';

export default function TeacherActivitiesPage() {
  return (
    <DashboardShell
      role="teacher"
      title="My Toddler Activities"
      subtitle="Build interactive toddler activities and submit them for admin approval"
    >
      <ActivityBankView role="teacher" />
    </DashboardShell>
  );
}
