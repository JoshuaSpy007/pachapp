import React, { useEffect, useState } from "react";
import { Leaf } from "lucide-react";
import LoginPage from "./pages/LoginPage";
import ITProfessionalPortal from "./ITProfessionalPortal";
import DistrictAdminPortal from "./DistrictAdminPortal";
import SuperAdminPortal from "./SuperAdminPortal";
import { clearToken, getToken, portalApi } from "./api/client";

class PortalErrorBoundary extends React.Component {
  constructor(props) {
    super(props);
    this.state = { error: null };
  }
  static getDerivedStateFromError(error) {
    return { error };
  }
  render() {
    if (this.state.error) {
      return (
        <div className="m-6 p-5 rounded-2xl border border-rose-200 bg-rose-50 text-rose-900 text-sm">
          <div className="font-bold mb-1">Portal Render Error</div>
          <pre className="whitespace-pre-wrap text-xs">{String(this.state.error)}</pre>
        </div>
      );
    }
    return this.props.children;
  }
}

export default function App() {
  const [currentUser, setCurrentUser] = useState(null);
  const [booting, setBooting] = useState(true);

  useEffect(() => {
    const token = getToken();
    if (!token) {
      setBooting(false);
      return;
    }
    portalApi
      .me()
      .then((user) => setCurrentUser(user))
      .catch(() => {
        clearToken();
        setCurrentUser(null);
      })
      .finally(() => setBooting(false));
  }, []);

  const handleLogout = () => {
    clearToken();
    setCurrentUser(null);
  };

  if (booting) {
    return (
      <div className="min-h-screen bg-[#f6f7f4] flex flex-col items-center justify-center gap-3 text-sm text-stone-600">
        <div className="w-11 h-11 rounded-2xl bg-[#0f766e] text-white flex items-center justify-center shadow-sm animate-pulse">
          <Leaf className="w-5 h-5" />
        </div>
        <span className="font-medium">Loading Pachapp Administration...</span>
      </div>
    );
  }

  if (!currentUser || typeof currentUser !== "object") {
    return <LoginPage onLogin={setCurrentUser} />;
  }

  return (
    <PortalErrorBoundary>
      {currentUser.role === "IT_PRO" && (
        <ITProfessionalPortal currentUser={currentUser} onLogout={handleLogout} />
      )}

      {currentUser.role === "DISTRICT_ADMIN" && (
        <DistrictAdminPortal currentUser={currentUser} onLogout={handleLogout} />
      )}

      {currentUser.role === "SUPER_ADMIN" && (
        <SuperAdminPortal currentUser={currentUser} onLogout={handleLogout} />
      )}
    </PortalErrorBoundary>
  );
}
