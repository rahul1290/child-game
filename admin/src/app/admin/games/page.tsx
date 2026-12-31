'use client';

import React, { useEffect, useState } from 'react';
import { apiRequest } from '@/lib/api-client';
import { GameConfig } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminGamesPage() {
  const [games, setGames] = useState<GameConfig[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<GameConfig[]>('/games?include_inactive=1');
      setGames(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load games');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const toggleActive = async (game: GameConfig) => {
    await apiRequest(`/admin/games/${game.id}`, {
      method: 'PUT',
      body: JSON.stringify({ is_active: !game.is_active }),
    });
    load();
  };

  return (
    <DashboardShell role="admin" title="Game Management" subtitle="Configure modular educational games without changing question schemas">
      {loading ? (
        <LoadingState />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {games.map((g) => (
            <div key={g.id} className="bg-white border border-slate-200 rounded-2xl p-6 space-y-3 shadow-sm">
              <div className="flex items-center justify-between">
                <span className="text-xs font-bold uppercase text-indigo-600">{g.game_engine_type}</span>
                <button
                  onClick={() => toggleActive(g)}
                  className={`px-3 py-1 rounded-full text-xs font-semibold ${g.is_active ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-600'}`}
                >
                  {g.is_active ? 'Active' : 'Disabled'}
                </button>
              </div>
              <h3 className="text-lg font-bold text-slate-900">{g.name_en} ({g.name_hi})</h3>
              <p className="text-sm text-slate-600">{g.description_en}</p>
              <pre className="bg-slate-50 border border-slate-200 rounded-xl p-3 text-xs overflow-x-auto">
                {JSON.stringify(g.config_json, null, 2)}
              </pre>
            </div>
          ))}
        </div>
      )}
    </DashboardShell>
  );
}
