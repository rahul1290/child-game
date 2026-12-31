'use client';

import React, { useEffect, useState } from 'react';
import { Upload, Volume2 } from 'lucide-react';
import { apiRequest } from '@/lib/api-client';
import { Character } from '@/types/api';
import { DashboardShell } from '@/components/ui/DashboardShell';
import { ErrorState, LoadingState } from '@/components/ui/StateViews';

const API_HOST = (process.env.NEXT_PUBLIC_API_BASE_URL || 'http://127.0.0.1:8000/api/v1').replace(/\/api\/v1\/?$/, '');

export default function AdminCharactersPage() {
  const [characters, setCharacters] = useState<Character[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [selectedState, setSelectedState] = useState('celebrating');
  const [format, setFormat] = useState<'lottie' | 'rive'>('lottie');
  const [animFile, setAnimFile] = useState<File | null>(null);
  const [previewState, setPreviewState] = useState('idle');

  const [audioEvent, setAudioEvent] = useState('correct');
  const [audioLang, setAudioLang] = useState<'en' | 'hi'>('en');
  const [messageText, setMessageText] = useState('Yay! You got it right!');
  const [audioFile, setAudioFile] = useState<File | null>(null);
  const [savingAudio, setSavingAudio] = useState(false);

  const load = async () => {
    setLoading(true);
    try {
      const res = await apiRequest<Character[]>('/characters');
      setCharacters(res.data);
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Failed to load characters');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    load();
  }, []);

  const uploadAnimation = async (charId: number, e: React.FormEvent) => {
    e.preventDefault();
    if (!animFile) return;
    try {
      const fd = new FormData();
      fd.append('state_key', selectedState);
      fd.append('format', format);
      fd.append('file', animFile);
      fd.append('is_published', '1');
      await apiRequest(`/characters/${charId}/animations`, {
        method: 'POST',
        body: fd,
      });
      setAnimFile(null);
      load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Animation upload failed');
    }
  };

  const uploadReactionAudio = async (charId: number, e: React.FormEvent) => {
    e.preventDefault();
    if (!messageText.trim()) return;
    setSavingAudio(true);
    try {
      let audioPath: string | null = null;
      if (audioFile) {
        const fd = new FormData();
        fd.append('file', audioFile);
        fd.append('media_role', 'character_audio');
        const mediaRes = await apiRequest<{ file_path: string }>('/media/upload', {
          method: 'POST',
          body: fd,
        });
        audioPath = mediaRes.data.file_path;
      }

      await apiRequest(`/characters/${charId}/messages`, {
        method: 'POST',
        body: JSON.stringify({
          event_key: audioEvent,
          language_code: audioLang,
          message_text: messageText,
          audio_path: audioPath,
        }),
      });
      setAudioFile(null);
      await load();
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : 'Audio upload failed');
    } finally {
      setSavingAudio(false);
    }
  };

  return (
    <DashboardShell role="admin" title="Character Management" subtitle="Manage Milo animations, voices & custom MP3/WAV audio clips">
      {loading ? (
        <LoadingState />
      ) : error ? (
        <ErrorState message={error} onRetry={load} />
      ) : (
        <div className="space-y-6">
          {characters.map((ch) => (
            <div key={ch.id} className="bg-white border border-slate-200 rounded-2xl p-6 space-y-5 shadow-sm">
              <div className="flex flex-wrap items-center justify-between gap-4">
                <div className="flex items-center gap-4">
                  <div className="h-16 w-16 rounded-2xl bg-indigo-100 flex items-center justify-center text-4xl">
                    🦉
                  </div>
                  <div>
                    <h3 className="text-xl font-bold text-slate-900">
                      {ch.name_en} ({ch.name_hi})
                    </h3>
                    <p className="text-sm text-slate-600">{ch.description_en}</p>
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <span className="text-xs font-semibold text-slate-500">Preview State:</span>
                  <select
                    value={previewState}
                    onChange={(e) => setPreviewState(e.target.value)}
                    className="rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-semibold"
                  >
                    {['idle', 'wave', 'talking', 'thinking', 'happy', 'encouraging', 'celebrating'].map((s) => (
                      <option key={s} value={s}>{s}</option>
                    ))}
                  </select>
                  <span className="px-3 py-1.5 rounded-xl bg-indigo-50 text-indigo-700 text-xs font-bold capitalize">
                    Active: {previewState}
                  </span>
                </div>
              </div>

              <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-7 gap-2">
                {(ch.animations || []).map((a) => (
                  <div key={a.id} className="rounded-xl border border-slate-200 p-3 text-center bg-slate-50">
                    <p className="text-xs font-bold capitalize text-slate-900">{a.state_key}</p>
                    <p className="text-[11px] uppercase text-indigo-600 font-semibold">{a.format} v{a.asset_version}</p>
                    <p className="text-[10px] text-emerald-600 mt-0.5">{a.is_published ? 'Published' : 'Draft'}</p>
                  </div>
                ))}
              </div>

              <form onSubmit={(e) => uploadAnimation(ch.id, e)} className="border-t border-slate-100 pt-4 flex flex-wrap gap-3 items-center">
                <select value={selectedState} onChange={(e) => setSelectedState(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-2 text-xs">
                  {['idle', 'wave', 'talking', 'thinking', 'happy', 'encouraging', 'celebrating'].map((s) => (
                    <option key={s} value={s}>{s}</option>
                  ))}
                </select>
                <select value={format} onChange={(e) => setFormat(e.target.value as 'lottie' | 'rive')} className="rounded-xl border border-slate-300 px-3 py-2 text-xs">
                  <option value="lottie">Lottie (.json)</option>
                  <option value="rive">Rive (.riv)</option>
                </select>
                <input
                  type="file"
                  required
                  accept=".json,.riv"
                  onChange={(e) => setAnimFile(e.target.files?.[0] || null)}
                  className="text-xs"
                />
                <button type="submit" className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-indigo-600 text-white text-xs font-semibold">
                  <Upload className="h-3.5 w-3.5" /> Upload &amp; Publish State
                </button>
              </form>

              {/* Milo Custom Voice Audio Clip & Reaction Message */}
              <div className="border-t border-slate-100 pt-4 space-y-3">
                <h4 className="text-xs font-bold uppercase text-slate-500 flex items-center gap-1.5">
                  <Volume2 className="h-4 w-4 text-emerald-600" /> Upload Custom Milo Sound / Voice Clip (MP3 / WAV / OGG)
                </h4>
                <form onSubmit={(e) => uploadReactionAudio(ch.id, e)} className="flex flex-wrap gap-2.5 items-center">
                  <select value={audioEvent} onChange={(e) => setAudioEvent(e.target.value)} className="rounded-xl border border-slate-300 px-3 py-2 text-xs">
                    {['greeting', 'question_start', 'thinking', 'correct', 'incorrect', 'level_complete'].map((ev) => (
                      <option key={ev} value={ev}>{ev}</option>
                    ))}
                  </select>
                  <select value={audioLang} onChange={(e) => setAudioLang(e.target.value as 'en' | 'hi')} className="rounded-xl border border-slate-300 px-3 py-2 text-xs">
                    <option value="en">English (en)</option>
                    <option value="hi">Hindi (hi)</option>
                  </select>
                  <input
                    type="text"
                    required
                    value={messageText}
                    onChange={(e) => setMessageText(e.target.value)}
                    placeholder="Reaction text..."
                    className="rounded-xl border border-slate-300 px-3 py-2 text-xs min-w-[210px] flex-1"
                  />
                  <input
                    type="file"
                    accept=".mp3,.wav,.ogg,audio/*"
                    onChange={(e) => setAudioFile(e.target.files?.[0] || null)}
                    className="text-xs"
                  />
                  <button
                    type="submit"
                    disabled={savingAudio}
                    className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-emerald-600 text-white text-xs font-semibold disabled:opacity-50"
                  >
                    <Upload className="h-3.5 w-3.5" /> {savingAudio ? 'Saving...' : 'Save Sound & Message'}
                  </button>
                </form>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-2.5 pt-1">
                  {(ch.messages || []).map((m) => (
                    <div key={m.id} className="rounded-xl bg-slate-50 border border-slate-200 px-3 py-2.5 text-xs space-y-1.5">
                      <div className="flex items-center justify-between">
                        <span className="font-bold uppercase text-indigo-600">
                          {m.event_key} ({m.language_code})
                        </span>
                        {m.audio_path && (
                          <span className="px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 font-semibold text-[10px]">
                            Custom Audio
                          </span>
                        )}
                      </div>
                      <p className="text-slate-700">{m.message_text}</p>
                      {m.audio_path && (
                        <audio
                          controls
                          className="w-full h-8"
                          src={`${API_HOST}/storage/${m.audio_path.replace(/^\/+/, '')}`}
                        />
                      )}
                    </div>
                  ))}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </DashboardShell>
  );
}
