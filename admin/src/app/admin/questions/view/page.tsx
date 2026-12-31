'use client';

import React, { Suspense } from 'react';
import { QuestionDetailView } from '@/components/questions/QuestionDetailView';
import { LoadingState } from '@/components/ui/StateViews';

export default function AdminQuestionViewPage() {
  return (
    <Suspense fallback={<LoadingState label="Loading question..." />}>
      <QuestionDetailView role="admin" />
    </Suspense>
  );
}
