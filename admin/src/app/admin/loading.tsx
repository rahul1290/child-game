import { LoadingState } from '@/components/ui/StateViews';

export default function AdminLoading() {
  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center">
      <LoadingState label="Loading admin console..." />
    </div>
  );
}
