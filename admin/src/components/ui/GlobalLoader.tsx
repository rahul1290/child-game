'use client';

import React, { useEffect, useState } from 'react';
import { Loader2 } from 'lucide-react';
import { subscribeLoading } from '@/lib/api-client';

export function GlobalLoader() {
  const [pendingCount, setPendingCount] = useState(0);

  useEffect(() => {
    return subscribeLoading(setPendingCount);
  }, []);

  if (pendingCount === 0) return null;

  return (
    <>
      {/* Top thin animated progress bar across all routes */}
      <div
        className="fixed top-0 left-0 right-0 z-50 h-1 bg-indigo-100 overflow-hidden pointer-events-none"
        role="progressbar"
        aria-label="Loading"
      >
        <div className="h-full w-1/2 bg-indigo-600 animate-pulse rounded-r-full" />
      </div>

      {/* Subtle corner badge so users always see active loading feedback */}
      <div className="fixed bottom-4 right-4 z-50 flex items-center gap-2 px-3.5 py-2 rounded-full bg-slate-900/90 text-white text-xs font-semibold shadow-lg backdrop-blur-sm pointer-events-none">
        <Loader2 className="h-3.5 w-3.5 animate-spin text-indigo-300" />
        <span>Loading...</span>
      </div>
    </>
  );
}
