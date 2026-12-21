import { lazy, Suspense } from 'react';
import { BrowserRouter, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import Layout from './components/layout/Layout';
import { AnchoredToastProvider, ToastProvider } from './components/ui/toast';
import { PetLiveProvider } from './context/PetLiveProvider';

const HomePage = lazy(() => import('./pages/HomePage'));
const DevicesPage = lazy(() => import('./pages/petlive/DevicesPage'));
const RecipesPage = lazy(() => import('./pages/RecipesPage'));
const CommunityPage = lazy(() => import('./pages/petlive/CommunityPage'));
const ProfilePage = lazy(() => import('./pages/petlive/ProfilePage'));
const HealthDetailPage = lazy(() => import('./pages/petlive/HealthDetailPage'));
const WeightPage = lazy(() => import('./pages/petlive/WeightPage'));
const DietRecordsPage = lazy(() => import('./pages/petlive/DietRecordsPage'));
const AgentPage = lazy(() => import('./pages/petlive/AgentPage'));
const PetOnboardingPage = lazy(() => import('./pages/petlive/PetOnboardingPage'));
const DemoLoginPage = lazy(() => import('./pages/DemoLoginPage'));
const DietPlanSetupPage = lazy(() => import('./pages/diet/DietPlanSetupPage'));
const DietPreviewRunPage = lazy(() => import('./pages/diet/DietPreviewRunPage'));

function RouteFallback() {
  return (
    <div className="grid min-h-[100dvh] place-items-center bg-petlive-paper">
      <div className="size-8 animate-spin rounded-full border-2 border-petlive-moss border-t-transparent motion-reduce:animate-none" />
    </div>
  );
}

function PreserveRedirect({ to }) {
  const location = useLocation();
  return <Navigate replace state={location.state} to={`${to}${location.search}`} />;
}

export default function App() {
  return (
    <BrowserRouter>
      <PetLiveProvider>
        <ToastProvider position="top-center">
          <AnchoredToastProvider>
            <Suspense fallback={<RouteFallback />}>
              <Routes>
                <Route element={<Layout />}>
                  <Route path="/" element={<HomePage />} />
                  <Route path="/devices" element={<DevicesPage />} />
                  <Route path="/recipes" element={<DietPlanSetupPage />} />
                  <Route path="/recipes/result" element={<RecipesPage />} />
                  <Route path="/community" element={<CommunityPage />} />
                  <Route path="/profile" element={<ProfilePage />} />
                </Route>
                <Route path="/health/weight" element={<WeightPage />} />
                <Route path="/health/dietRecords" element={<DietRecordsPage />} />
                <Route path="/health/:metric" element={<HealthDetailPage />} />
                <Route path="/agent" element={<AgentPage />} />
                <Route path="/diet/customize" element={<PreserveRedirect to="/recipes" />} />
                <Route path="/diet/preview" element={<DietPreviewRunPage />} />
                <Route path="/diet/detailed" element={<PreserveRedirect to="/diet/preview" />} />
                <Route path="/petlive/onboarding/:step" element={<PetOnboardingPage />} />
                <Route path="/login" element={<DemoLoginPage />} />
                <Route path="*" element={<Navigate to="/" replace />} />
              </Routes>
            </Suspense>
          </AnchoredToastProvider>
        </ToastProvider>
      </PetLiveProvider>
    </BrowserRouter>
  );
}
