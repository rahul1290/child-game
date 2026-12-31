'use client';

import { DashboardShell } from '@/components/ui/DashboardShell';

export default function AdminSettingsPage() {
  return (
    <DashboardShell role="admin" title="Platform Settings" subtitle="Security, child privacy, and legacy stack compliance notes">
      <div className="bg-white border border-slate-200 rounded-2xl p-6 space-y-4 max-w-3xl">
        <h3 className="text-base font-bold text-slate-900">Child Privacy &amp; Commercial Readiness</h3>
        <ul className="list-disc pl-5 text-sm text-slate-700 space-y-1.5">
          <li>Parent-managed student profiles collect only display nickname, grade class, and preferred language (EN/HI).</li>
          <li>No public chat, no ad SDKs, and no precise geolocation tracking are enabled.</li>
          <li>Online student API endpoints omit canonical answer keys; offline sync packs use versioned SQLite checksums.</li>
          <li>Backend stack (Laravel 7.x / PHP 7.4) is pinned per project specification; review <code>shared/documentation/upgrade-path.md</code> before long-term production scaling.</li>
        </ul>
      </div>
    </DashboardShell>
  );
}
