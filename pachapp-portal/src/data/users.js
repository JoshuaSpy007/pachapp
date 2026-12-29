// src/data/users.js
// DEMO credentials for testing in VS Code (replace with Spring Boot JWT auth later)

export const USERS = [
  // --- IT PROFESSIONAL (1 Local Body) ---
  {
    username: "it.meppadi",
    password: "Meppadi@123",
    role: "IT_PRO",
    name: "Meppadi IT Officer",
    scope: "Meppadi Grama Panchayat",
    localBodyId: "meppadi_gp",
    districtId: "wayanad",
  },

  // --- STATE SUPER ADMIN (All 14 Districts) ---
  {
    username: "superadmin",
    password: "Kerala@2026",
    role: "SUPER_ADMIN",
    name: "Kerala State Super Admin",
    scope: "All 14 Districts",
    districtId: null,
  },

  // --- 14 DISTRICT ADMINS (1 per Kerala District) ---
  { username: "admin.tvm", password: "Tvm@123", role: "DISTRICT_ADMIN", name: "Thiruvananthapuram Admin", scope: "Thiruvananthapuram", districtId: "thiruvananthapuram" },
  { username: "admin.kollam", password: "Kollam@123", role: "DISTRICT_ADMIN", name: "Kollam Admin", scope: "Kollam", districtId: "kollam" },
  { username: "admin.pta", password: "Pta@123", role: "DISTRICT_ADMIN", name: "Pathanamthitta Admin", scope: "Pathanamthitta", districtId: "pathanamthitta" },
  { username: "admin.alappuzha", password: "Alpy@123", role: "DISTRICT_ADMIN", name: "Alappuzha Admin", scope: "Alappuzha", districtId: "alappuzha" },
  { username: "admin.kottayam", password: "Ktm@123", role: "DISTRICT_ADMIN", name: "Kottayam Admin", scope: "Kottayam", districtId: "kottayam" },
  { username: "admin.idukki", password: "Idk@123", role: "DISTRICT_ADMIN", name: "Idukki Admin", scope: "Idukki", districtId: "idukki" },
  { username: "admin.ernakulam", password: "Ekm@123", role: "DISTRICT_ADMIN", name: "Ernakulam Admin", scope: "Ernakulam", districtId: "ernakulam" },
  { username: "admin.thrissur", password: "Tsr@123", role: "DISTRICT_ADMIN", name: "Thrissur Admin", scope: "Thrissur", districtId: "thrissur" },
  { username: "admin.palakkad", password: "Pkd@123", role: "DISTRICT_ADMIN", name: "Palakkad Admin", scope: "Palakkad", districtId: "palakkad" },
  { username: "admin.malappuram", password: "Mlp@123", role: "DISTRICT_ADMIN", name: "Malappuram Admin", scope: "Malappuram", districtId: "malappuram" },
  { username: "admin.kozhikode", password: "Kkd@123", role: "DISTRICT_ADMIN", name: "Kozhikode Admin", scope: "Kozhikode", districtId: "kozhikode" },
  { username: "admin.wayanad", password: "Wyd@123", role: "DISTRICT_ADMIN", name: "Wayanad Admin", scope: "Wayanad", districtId: "wayanad" },
  { username: "admin.kannur", password: "Knr@123", role: "DISTRICT_ADMIN", name: "Kannur Admin", scope: "Kannur", districtId: "kannur" },
  { username: "admin.kasaragod", password: "Ksd@123", role: "DISTRICT_ADMIN", name: "Kasaragod Admin", scope: "Kasaragod", districtId: "kasaragod" },
];