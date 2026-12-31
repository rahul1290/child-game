import type { Metadata } from 'next';
import './globals.css';
import { AuthProvider } from '@/lib/auth-context';
import { GlobalLoader } from '@/components/ui/GlobalLoader';

export const metadata: Metadata = {
  title: 'Kids Learning Platform — Admin & Teacher Studio',
  description: 'Bilingual educational gaming platform management & visual question editor',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <AuthProvider>
          <GlobalLoader />
          {children}
        </AuthProvider>
      </body>
    </html>
  );
}
