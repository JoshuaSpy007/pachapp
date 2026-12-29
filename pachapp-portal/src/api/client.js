const API_BASE = (import.meta.env.VITE_API_BASE_URL || "").replace(/\/$/, "");
const TOKEN_KEY = "pachapp_portal_token";

export function getToken() {
  return localStorage.getItem(TOKEN_KEY);
}

export function setToken(token) {
  if (token) {
    localStorage.setItem(TOKEN_KEY, token);
  } else {
    localStorage.removeItem(TOKEN_KEY);
  }
}

export function clearToken() {
  localStorage.removeItem(TOKEN_KEY);
}

export async function apiRequest(path, options = {}) {
  const token = getToken();
  const headers = {
    "Content-Type": "application/json",
    ...(options.headers || {}),
  };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const res = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers,
  });

  if (res.status === 204) return null;

  const text = await res.text();
  let data = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = { message: text };
    }
  }

  if (!res.ok) {
    const message =
      data?.message ||
      data?.error ||
      `Request failed (${res.status})`;
    const err = new Error(message);
    err.status = res.status;
    throw err;
  }

  return data;
}

export const portalApi = {
  // Auth
  login: (username, password) =>
    apiRequest("/api/v1/portal/auth/login", {
      method: "POST",
      body: JSON.stringify({ username, password }),
    }),
  me: () => apiRequest("/api/v1/portal/auth/me"),

  // IT Professional
  itOverview: () => apiRequest("/api/v1/portal/it/overview"),
  listHouseholds: () => apiRequest("/api/v1/portal/it/households"),
  approveHousehold: (id) =>
    apiRequest(`/api/v1/portal/it/households/${id}/approve`, { method: "POST" }),
  listVerificationQueue: () => apiRequest("/api/v1/portal/it/verification-queue"),
  reviewPickup: (id, status, reviewNote = null) =>
    apiRequest(`/api/v1/portal/it/pickups/${id}/review`, {
      method: "POST",
      body: JSON.stringify({ status, reviewNote }),
    }),
  listWorkers: () => apiRequest("/api/v1/portal/it/workers"),
  createWorker: (payload) =>
    apiRequest("/api/v1/portal/it/workers", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  listTasks: () => apiRequest("/api/v1/portal/it/tasks"),
  createTask: (payload) =>
    apiRequest("/api/v1/portal/it/tasks", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  listPlasticWarnings: () => apiRequest("/api/v1/portal/it/plastic-warnings"),
  sendPlasticWarning: (householdId) =>
    apiRequest(`/api/v1/portal/it/plastic-warnings/${householdId}/notify`, {
      method: "POST",
    }),
  listIssues: () => apiRequest("/api/v1/portal/it/issues"),
  escalateTicket: (ticketId) =>
    apiRequest(`/api/v1/portal/it/issues/${ticketId}/escalate`, {
      method: "POST",
    }),
  createDirectEscalation: (payload) =>
    apiRequest("/api/v1/portal/it/escalations", {
      method: "POST",
      body: JSON.stringify(payload),
    }),

  // District Admin
  districtOverview: () => apiRequest("/api/v1/portal/district/overview"),
  listLocalBodies: () => apiRequest("/api/v1/portal/district/local-bodies"),
  createLocalBody: (payload) =>
    apiRequest("/api/v1/portal/district/local-bodies", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  listDistrictEscalations: () => apiRequest("/api/v1/portal/district/escalations"),
  resolveDistrictEscalation: (id, resolutionNote = null) =>
    apiRequest(`/api/v1/portal/district/escalations/${id}/resolve`, {
      method: "POST",
      body: JSON.stringify({ resolutionNote }),
    }),

  // Super Admin
  superOverview: () => apiRequest("/api/v1/portal/super/overview"),
  listDistrictAdmins: () => apiRequest("/api/v1/portal/super/admins"),
  createDistrictAdmin: (payload) =>
    apiRequest("/api/v1/portal/super/admins", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  listSuperEscalations: () => apiRequest("/api/v1/portal/super/escalations"),
  resolveSuperEscalation: (id, resolutionNote = null) =>
    apiRequest(`/api/v1/portal/super/escalations/${id}/resolve`, {
      method: "POST",
      body: JSON.stringify({ resolutionNote }),
    }),
};
