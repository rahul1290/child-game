import Link from 'next/link';
import { GraduationCap, ShieldCheck, Sparkles } from 'lucide-react';

export default function HomePage() {
  return (
    <main className="min-h-screen bg-gradient-to-br from-indigo-50 via-white to-amber-50 flex items-center justify-center p-6">
      <div className="max-w-3xl w-full space-y-8 text-center">
        <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-indigo-100 text-indigo-700 text-xs font-bold uppercase tracking-wider">
          <Sparkles className="h-4 w-4" />
          Classes 1–8 • English &amp; हिन्दी
        </div>
        <div>
          <h1 className="text-3xl sm:text-4xl font-extrabold text-slate-900">
            Kids Learning &amp; Interactive Gaming Platform
          </h1>
          <p className="text-slate-600 mt-2 max-w-xl mx-auto text-sm sm:text-base">
            Select a portal to create interactive questions with Milo, review curriculum submissions, and publish offline learning packs.
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-6 text-left">
          <Link
            href="/admin/login"
            className="group bg-white rounded-2xl border border-slate-200 p-6 shadow-sm hover:shadow-md hover:border-indigo-400 transition"
          >
            <div className="h-12 w-12 rounded-xl bg-indigo-600 text-white flex items-center justify-center mb-4">
              <ShieldCheck className="h-6 w-6" />
            </div>
            <h2 className="text-lg font-bold text-slate-900 group-hover:text-indigo-600">
              Admin Console
            </h2>
            <p className="text-sm text-slate-600 mt-1">
              Manage classes, subjects, teachers, pending approvals, Milo character assets, and mobile releases.
            </p>
          </Link>

          <Link
            href="/teacher/login"
            className="group bg-white rounded-2xl border border-slate-200 p-6 shadow-sm hover:shadow-md hover:border-emerald-400 transition"
          >
            <div className="h-12 w-12 rounded-xl bg-emerald-600 text-white flex items-center justify-center mb-4">
              <GraduationCap className="h-6 w-6" />
            </div>
            <h2 className="text-lg font-bold text-slate-900 group-hover:text-emerald-600">
              Teacher Studio
            </h2>
            <p className="text-sm text-slate-600 mt-1">
              Build bilingual and interactive visual questions, preview mobile gameplay, and track review feedback.
            </p>
          </Link>
        </div>
      </div>
    </main>
  );
}
