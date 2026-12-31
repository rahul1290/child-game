'use client';

import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import {
  BarChart3,
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  FileCheck2,
  FileEdit,
  FileQuestion,
  FolderOpen,
  Gamepad2,
  GraduationCap,
  Layers,
  LayoutDashboard,
  Loader2,
  LogOut,
  Menu,
  MessageSquareWarning,
  Palette,
  Rocket,
  Settings,
  Smile,
  Sparkles,
  Users,
  X,
  XCircle,
} from 'lucide-react';
import { useAuth } from '@/lib/auth-context';
import { subscribeLoading } from '@/lib/api-client';
import { LoadingState } from './StateViews';

interface NavItem {
  label: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
}

const ADMIN_NAV: NavItem[] = [
  { label: 'Overview', href: '/admin', icon: LayoutDashboard },
  { label: 'Classes', href: '/admin/classes', icon: GraduationCap },
  { label: 'Subjects', href: '/admin/subjects', icon: BookOpen },
  { label: 'Topics', href: '/admin/topics', icon: Layers },
  { label: 'Question Bank', href: '/admin/questions', icon: FileQuestion },
  { label: 'Create Question', href: '/admin/questions/create', icon: FileEdit },
  { label: 'Visual Editor', href: '/admin/editor', icon: Palette },
  { label: 'Pending Approvals', href: '/admin/approvals', icon: ClipboardCheck },
  { label: 'Toddler Activities', href: '/admin/activities', icon: Gamepad2 },
  { label: 'Activity Editor', href: '/admin/activities/editor', icon: Sparkles },
  { label: 'Activity Approvals', href: '/admin/activities/approvals', icon: ClipboardCheck },
  { label: 'Teachers', href: '/admin/teachers', icon: Users },
  { label: 'Characters (Milo)', href: '/admin/characters', icon: Smile },
  { label: 'Asset Library', href: '/admin/assets', icon: FolderOpen },
  { label: 'Games', href: '/admin/games', icon: Gamepad2 },
  { label: 'Publishing', href: '/admin/publishing', icon: Rocket },
  { label: 'Analytics', href: '/admin/analytics', icon: BarChart3 },
  { label: 'Settings', href: '/admin/settings', icon: Settings },
];

const TEACHER_NAV: NavItem[] = [
  { label: 'Dashboard', href: '/teacher', icon: LayoutDashboard },
  { label: 'My Questions', href: '/teacher/questions', icon: FileQuestion },
  { label: 'Create Question', href: '/teacher/questions/create', icon: FileEdit },
  { label: 'Visual Editor', href: '/teacher/editor', icon: Palette },
  { label: 'Toddler Activities', href: '/teacher/activities', icon: Gamepad2 },
  { label: 'Activity Editor', href: '/teacher/activities/editor', icon: Sparkles },
  { label: 'Pending Submissions', href: '/teacher/submissions?status=pending', icon: ClipboardCheck },
  { label: 'Approved Questions', href: '/teacher/submissions?status=approved', icon: CheckCircle2 },
  { label: 'Rejected Questions', href: '/teacher/submissions?status=rejected', icon: XCircle },
  { label: 'Revision Requests', href: '/teacher/submissions?status=changes_requested', icon: MessageSquareWarning },
];

export function DashboardShell({
  role,
  title,
  subtitle,
  actions,
  children,
}: {
  role: 'admin' | 'teacher';
  title: string;
  subtitle?: string;
  actions?: React.ReactNode;
  children: React.ReactNode;
}) {
  const { user, loading, logout } = useAuth();
  const pathname = usePathname();
  const router = useRouter();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [pendingRequests, setPendingRequests] = useState(0);
  const [navigatingTo, setNavigatingTo] = useState<string | null>(null);

  useEffect(() => {
    return subscribeLoading(setPendingRequests);
  }, []);

  useEffect(() => {
    setNavigatingTo(null);
  }, [pathname]);

  if (loading) {
    return <LoadingState label="Checking session..." />;
  }

  if (!user) {
    if (typeof window !== 'undefined') {
      router.replace(role === 'teacher' ? '/teacher/login' : '/admin/login');
    }
    return <LoadingState label="Redirecting to login..." />;
  }

  if (role === 'admin' && user.primary_role !== 'admin') {
    return (
      <div className="min-h-screen flex items-center justify-center bg-slate-50 p-6">
        <div className="bg-white rounded-2xl border border-slate-200 p-8 max-w-md text-center shadow-sm">
          <FileCheck2 className="h-10 w-10 text-rose-500 mx-auto mb-3" />
          <h2 className="text-lg font-semibold text-slate-900">Admin Access Required</h2>
          <p className="text-sm text-slate-600 mt-1">
            You are signed in as a {user.primary_role}. Please use the Teacher portal instead.
          </p>
          <div className="mt-5 flex gap-3 justify-center">
            <Link href="/teacher" className="px-4 py-2 rounded-lg bg-indigo-600 text-white text-sm font-medium">
              Go to Teacher Portal
            </Link>
          </div>
        </div>
      </div>
    );
  }

  if (role === 'teacher' && !['teacher', 'admin'].includes(user.primary_role)) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-slate-50 p-6">
        <div className="bg-white rounded-2xl border border-slate-200 p-8 max-w-md text-center">
          <h2 className="text-lg font-semibold text-slate-900">Teacher Access Required</h2>
        </div>
      </div>
    );
  }

  const navItems = role === 'admin' ? ADMIN_NAV : TEACHER_NAV;

  const handleLogout = async () => {
    await logout();
    router.push(role === 'teacher' ? '/teacher/login' : '/admin/login');
  };

  return (
    <div className="min-h-screen bg-slate-50 flex">
      {/* Mobile overlay */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 bg-slate-900/40 z-30 lg:hidden"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      {/* Sidebar */}
      <aside
        className={`fixed inset-y-0 left-0 z-40 w-64 bg-slate-900 text-slate-100 flex flex-col transition-transform lg:static lg:translate-x-0 ${
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        <div className="px-5 py-4 border-b border-slate-800 flex items-center justify-between">
          <div>
            <span className="text-xs uppercase tracking-wider text-indigo-400 font-semibold">
              {role === 'admin' ? 'Admin Console' : 'Teacher Studio'}
            </span>
            <h1 className="text-base font-bold text-white leading-tight">Kids Learning Platform</h1>
          </div>
          <button
            className="lg:hidden text-slate-400 hover:text-white"
            onClick={() => setSidebarOpen(false)}
            aria-label="Close sidebar"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <nav className="flex-1 overflow-y-auto px-3 py-4 space-y-1">
          {navItems.map((item) => {
            const Icon = item.icon;
            const targetPath = item.href.split('?')[0];
            const active = pathname === targetPath;
            const isItemLoading = navigatingTo === item.href;
            return (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => {
                  setSidebarOpen(false);
                  if (targetPath !== pathname) {
                    setNavigatingTo(item.href);
                  }
                }}
                className={`flex items-center gap-3 px-3 py-2 rounded-lg text-sm font-medium transition-colors ${
                  active
                    ? 'bg-indigo-600 text-white'
                    : 'text-slate-300 hover:bg-slate-800 hover:text-white'
                }`}
              >
                {isItemLoading ? (
                  <Loader2 className="h-4 w-4 shrink-0 animate-spin text-indigo-300" />
                ) : (
                  <Icon className="h-4 w-4 shrink-0" />
                )}
                <span className="truncate">{item.label}</span>
              </Link>
            );
          })}
        </nav>

        <div className="p-4 border-t border-slate-800 bg-slate-950/50">
          <div className="mb-3">
            <p className="text-sm font-medium text-white truncate">{user.name}</p>
            <p className="text-xs text-slate-400 truncate">{user.email}</p>
          </div>
          <button
            onClick={handleLogout}
            className="w-full flex items-center justify-center gap-2 px-3 py-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs font-medium text-slate-200"
          >
            <LogOut className="h-3.5 w-3.5" />
            Sign Out
          </button>
        </div>
      </aside>

      {/* Main content */}
      <div className="flex-1 flex flex-col min-w-0">
        <header className="bg-white border-b border-slate-200 px-4 sm:px-8 py-4 flex items-center justify-between gap-4 sticky top-0 z-20">
          <div className="flex items-center gap-3 min-w-0">
            <button
              className="lg:hidden p-2 rounded-lg border border-slate-200 text-slate-600"
              onClick={() => setSidebarOpen(true)}
              aria-label="Open menu"
            >
              <Menu className="h-5 w-5" />
            </button>
            <div className="min-w-0">
              <h2 className="text-lg sm:text-xl font-bold text-slate-900 truncate">{title}</h2>
              {subtitle && <p className="text-xs sm:text-sm text-slate-500 truncate">{subtitle}</p>}
            </div>
          </div>
          <div className="flex items-center gap-2 shrink-0">
            {(pendingRequests > 0 || navigatingTo !== null) && (
              <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-indigo-50 border border-indigo-200 text-indigo-700 text-xs font-semibold">
                <Loader2 className="h-3.5 w-3.5 animate-spin" />
                <span className="hidden sm:inline">Loading...</span>
              </span>
            )}
            {actions}
          </div>
        </header>

        <main className="flex-1 p-4 sm:p-8 max-w-7xl w-full mx-auto">
          {navigatingTo ? <LoadingState label="Loading page..." /> : children}
        </main>
      </div>
    </div>
  );
}
