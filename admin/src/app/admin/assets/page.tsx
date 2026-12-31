'use client';

import React, { useEffect, useState } from 'react';
import { Trash2, Upload } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { QuestionMedia } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { EmptyState, ErrorState, LoadingState } from '@/components/ui/StateViews';

export default function AdminAssetsPage() {
  const [assets, setAssets] = useState<QuestionMedia[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [file, setFile] = useState<File | null>(null);
  const [mediaRole, setMediaRole] = useState('library_asset');
  const [uploading, setUploading] = useState(false);

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<QuestionMedia[]>('/media');
      setAssets(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load media library');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const handleUpload = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!file) return;
    setUploading(true);
    try {
      const fd = new FormData();
      fd.append('file', file);
      fd.append('media_role', mediaRole);
      await apiRequest('/media/upload', { method: 'POST', body: fd });
      setFile(null);
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Upload failed');
    } finally {
      setUploading(false);
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('Delete this asset?')) return;
    await apiRequest(`/media/${id}`, { method: 'DELETE' });
    load();
  };

  return (
    <DashboardShell role="admin" title="Asset Library" subtitle="Upload verified images, audio clips, and animations">
      <div className="space-y-6">
        <form onSubmit={handleUpload} className="bg-white border border-slate-200 rounded-2xl p-4 flex flex-wrap items-center gap-3">
          <select value={mediaRole} onChange={(e) => setMediaRole(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-2 text-xs">
            <option value="library_asset">Library Image/Asset</option>
            <option value="prompt_image">Prompt Image</option>
            <option value="prompt_audio">Prompt Audio</option>
            <option value="character_audio">Character Audio</option>
          </select>
          <input
            type="file"
            required
            accept=".png,.jpg,.jpeg,.webp,.mp3,.wav,.ogg,.json,.riv"
            onChange={(e) => setFile(e.target.files?.[0] || null)}
            className="text-xs"
          />
          <button
            type="submit"
            disabled={uploading}
            className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-indigo-600 text-white text-xs font-semibold disabled:opacity-50"
          >
            <Upload className="h-4 w-4" /> {uploading ? 'Uploading...' : 'Upload Asset'}
          </button>
        </form>

        {loading ? (
          <LoadingState />
        ) : error ? (
          <ErrorState message={error} onRetry={load} />
        ) : assets.length === 0 ? (
          <EmptyState title="No uploaded assets yet" description="Upload PNG/JPEG/WEBP images or MP3/WAV audio clips." />
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {assets.map((a) => (
              <div key={a.id} className="bg-white border border-slate-200 rounded-2xl p-4 space-y-2 shadow-sm">
                <div className="flex items-center justify-between">
                  <span className="text-[11px] font-bold uppercase text-indigo-600">{a.media_role}</span>
                  <button onClick={() => handleDelete(a.id)} className="text-rose-500 hover:text-rose-700">
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
                <p className="text-sm font-semibold text-slate-900 truncate">{a.original_filename}</p>
                <p className="text-[11px] text-slate-500">{a.mime_type} • {(a.file_size_bytes / 1024).toFixed(1)} KB</p>
                <p className="text-[10px] font-mono text-slate-400 truncate">{a.checksum_sha256}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </DashboardShell>
  );
}
