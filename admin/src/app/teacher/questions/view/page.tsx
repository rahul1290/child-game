'use client';

import React, { Suspense } from 'react';
import { QuestionDetailView } from '@/components/questions/QuestionDetailView';
import { LoadingState } from '@/components/ui/StateViews';

export default function TeacherQuestionViewPage() {
  return (
    <Suspense fallback={<LoadingState label="Loading question..." />}>
      <QuestionDetailView role="teacher" />
    </Suspense>
  );
}
