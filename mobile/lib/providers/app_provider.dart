import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/strings.dart';
import '../models/models.dart';
import '../models/worker_models.dart';

class AppProvider extends ChangeNotifier {
  static const _langKey = 'pachapp_lang';
  static const _roleKey = 'pachapp_user_role';
  static const _pendingEmailKey = 'pachapp_pending_email';
  static const _cachedQrKey = 'pachapp_cached_house_qr';
  static const _cachedNameKey = 'pachapp_cached_house_name';
  static const _cachedAddrKey = 'pachapp_cached_house_addr';
  final ApiClient api = ApiClient();

  String? cachedHouseQr;
  String? cachedHouseName;
  String? cachedHouseAddress;

  bool initializing = true;
  bool authenticated = false;
  bool pendingVerification = false;
  String? pendingEmail;
  String? _pendingToken;
  String lang = 'en';
  String role = 'HOUSEHOLD';
  int currentTab = 0;

  bool get isWorker => role == 'WORKER';

  DashboardData? dashboard;
  HistoryData? history;
  WalletData? wallet;
  ProfileData? profile;
  List<VoucherItem> vouchers = [];
  List<AppNotificationItem> notifications = [];
  List<WardSummary> publicWards = [];

  // Worker state
  WorkerDashboard? workerDashboard;
  WorkerBonusSummary? workerBonuses;
  List<WorkerHistoryItem> workerHistory = [];
  WorkerCalendarData? workerCalendar;
  List<WorkerMessageItem> workerMessages = [];
  WorkerProfile? workerProfile;

  bool loadingDashboard = false;
  bool loadingHistory = false;
  bool loadingWallet = false;
  bool loadingProfile = false;
  String? errorMessage;

  AppStrings get s => AppStrings(lang);

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString(_langKey) ?? 'en';
    role = prefs.getString(_roleKey) ?? 'HOUSEHOLD';
    cachedHouseQr = prefs.getString(_cachedQrKey);
    cachedHouseName = prefs.getString(_cachedNameKey);
    cachedHouseAddress = prefs.getString(_cachedAddrKey);
    final token = await api.getToken();
    final savedPendingEmail = prefs.getString(_pendingEmailKey);

    if (token != null && token.isNotEmpty) {
      if (savedPendingEmail != null && savedPendingEmail.isNotEmpty) {
        pendingVerification = true;
        pendingEmail = savedPendingEmail;
        _pendingToken = token;
      } else {
        // Always derive the true role from the JWT payload so stale prefs never route to the wrong shell
        final jwtRole = _extractRoleFromJwt(token);
        if (jwtRole != null && jwtRole.isNotEmpty) {
          role = jwtRole;
          await prefs.setString(_roleKey, role);
        }
        authenticated = true;
        try {
          if (isWorker) {
            await refreshWorkerAll();
          } else {
            await refreshAll();
          }
        } on ApiException catch (e) {
          // Log out if the stored token is invalid (401) or belongs to a deleted/mismatched role account (403)
          if (e.statusCode == 401 || e.statusCode == 403) {
            await logout();
          } else {
            errorMessage = e.message;
          }
        }
      }
    }
    initializing = false;
    notifyListeners();
  }

  void setTab(int index) {
    currentTab = index;
    notifyListeners();
  }

  Future<String> getServerUrl() => api.getBaseUrl();

  Future<void> setServerUrl(String url) async {
    await api.setBaseUrl(url);
    notifyListeners();
  }

  Future<void> loadPublicWards() async {
    try {
      final res = await api.get('/api/v1/public/wards', auth: false);
      if (res is List) {
        publicWards = res.map((e) => WardSummary.fromJson(e)).toList();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setLanguage(String newLang) async {
    final normalized = newLang == 'ml' ? 'ml' : 'en';
    lang = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, normalized);
    notifyListeners();
    if (authenticated) {
      try {
        if (isWorker) {
          await api.patch('/api/v1/worker/me/language', body: {'language': normalized});
        } else {
          await api.patch('/api/v1/household/me/language', body: {'language': normalized});
        }
      } catch (_) {}
    }
  }

  Future<void> login(String identifier, String password) async {
    final res = await api.post(
      '/api/v1/auth/login',
      auth: false,
      body: {'identifier': identifier.trim(), 'password': password},
    );
    await _handleAuthResponse(res);
  }

  Future<void> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required String houseNumber,
    required String locality,
    int? wardId,
    String? wardName,
    String? localBodyName,
    String? district,
  }) async {
    final body = <String, dynamic>{
      'fullName': fullName.trim(),
      'password': password,
      'houseNumber': houseNumber.trim(),
      'locality': locality.trim(),
      'preferredLanguage': lang,
    };
    if (email != null && email.trim().isNotEmpty) body['email'] = email.trim();
    if (phone != null && phone.trim().isNotEmpty) body['phone'] = phone.trim();
    if (wardId != null) {
      body['wardId'] = wardId;
    } else {
      body['wardName'] = wardName?.trim();
      body['localBodyName'] = localBodyName?.trim();
      body['district'] = district?.trim();
    }

    final res = await api.post('/api/v1/auth/register', auth: false, body: body);
    await _handleAuthResponse(res);
  }

  Future<void> _handleAuthResponse(dynamic res) async {
    final prefs = await SharedPreferences.getInstance();
    if (res['preferredLanguage'] != null) {
      lang = res['preferredLanguage'] == 'ml' ? 'ml' : 'en';
      await prefs.setString(_langKey, lang);
    }

    if (res['requiresEmailVerification'] == true) {
      pendingVerification = true;
      authenticated = false;
      pendingEmail = res['email']?.toString();
      _pendingToken = res['pendingToken']?.toString();
      await api.setToken(_pendingToken);
      if (pendingEmail != null && pendingEmail!.isNotEmpty) {
        await prefs.setString(_pendingEmailKey, pendingEmail!);
      }
      errorMessage = null;
      notifyListeners();
      return;
    }

    await _promoteToAuthenticated(res);
  }

  Future<void> _promoteToAuthenticated(dynamic res) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingEmailKey);
    await api.setToken(res['token']);
    role = (res['role'] ?? 'HOUSEHOLD').toString().toUpperCase();
    await prefs.setString(_roleKey, role);
    pendingVerification = false;
    pendingEmail = null;
    _pendingToken = null;
    authenticated = true;
    currentTab = 0;
    errorMessage = null;
    if (isWorker) {
      await refreshWorkerAll();
    } else {
      await refreshAll();
    }
    notifyListeners();
  }

  /// Checks whether the user's email has been verified.
  /// Returns true when verified and already promoted to Dashboard.
  Future<bool> checkEmailVerificationStatus() async {
    if (!pendingVerification) return false;
    try {
      final res = await api.get('/api/v1/auth/verification-status');
      if (res is Map && res['emailVerified'] == true && res['auth'] != null) {
        // Brief pause handled in UI before switching, or promote immediately
        await _promoteToAuthenticated(res['auth']);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isEmailVerifiedOnly() async {
    if (!pendingVerification) return false;
    final res = await api.get('/api/v1/auth/verification-status');
    if (res is Map && res['emailVerified'] == true && res['auth'] != null) {
      _promotedAuthPayload = res['auth'];
      return true;
    }
    return false;
  }

  dynamic _promotedAuthPayload;

  Future<void> completeEmailVerification() async {
    if (_promotedAuthPayload != null) {
      final payload = _promotedAuthPayload;
      _promotedAuthPayload = null;
      await _promoteToAuthenticated(payload);
    }
  }

  Future<void> verifyEmailWithCode(String code) async {
    final res = await api.post('/api/v1/auth/verify-code', body: {'code': code.trim()});
    _promotedAuthPayload = res;
  }

  Future<void> resendVerificationEmail() async {
    await api.post('/api/v1/auth/resend-verification');
  }

  Future<void> updatePendingEmail(String newEmail) async {
    final res = await api.patch(
      '/api/v1/auth/pending-email',
      body: {'email': newEmail.trim()},
    );
    await _handleAuthResponse(res);
  }

  Future<void> forgotPassword(String email) async {
    await api.post(
      '/api/v1/auth/forgot-password',
      auth: false,
      body: {'email': email.trim()},
    );
  }

  Future<void> resetPassword(String email, String code, String newPassword) async {
    await api.post(
      '/api/v1/auth/reset-password',
      auth: false,
      body: {
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  Future<void> updateProfile({
    required String fullName,
    String? phone,
    required String houseNumber,
    required String locality,
  }) async {
    final res = await api.patch(
      '/api/v1/household/me/profile',
      body: {
        'fullName': fullName.trim(),
        'phone': phone?.trim(),
        'houseNumber': houseNumber.trim(),
        'locality': locality.trim(),
      },
    );
    profile = ProfileData.fromJson(res);
    await Future.wait([fetchDashboard(), fetchHistory()]);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingEmailKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_cachedQrKey);
    await prefs.remove(_cachedNameKey);
    await prefs.remove(_cachedAddrKey);
    cachedHouseQr = null;
    cachedHouseName = null;
    cachedHouseAddress = null;
    await api.setToken(null);
    authenticated = false;
    role = 'HOUSEHOLD';
    pendingVerification = false;
    pendingEmail = null;
    _pendingToken = null;
    _promotedAuthPayload = null;
    dashboard = null;
    history = null;
    wallet = null;
    profile = null;
    vouchers = [];
    notifications = [];
    workerDashboard = null;
    workerBonuses = null;
    workerHistory = [];
    workerCalendar = null;
    workerMessages = [];
    workerProfile = null;
    errorMessage = null;
    currentTab = 0;
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchDashboard(),
      fetchHistory(),
      fetchWallet(),
      fetchProfile(),
    ]);
  }

  Future<void> fetchDashboard() async {
    loadingDashboard = true;
    errorMessage = null;
    notifyListeners();
    try {
      final res = await api.get('/api/v1/household/me/dashboard');
      dashboard = DashboardData.fromJson(res);
      lang = dashboard!.preferredLanguage == 'ml' ? 'ml' : 'en';
    } on ApiException catch (e) {
      errorMessage = e.message;
      rethrow;
    } finally {
      loadingDashboard = false;
      notifyListeners();
    }
  }

  Future<void> fetchHistory() async {
    loadingHistory = true;
    notifyListeners();
    try {
      final res = await api.get('/api/v1/household/me/history');
      history = HistoryData.fromJson(res);
    } finally {
      loadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> fetchWallet() async {
    loadingWallet = true;
    notifyListeners();
    try {
      final res = await api.get('/api/v1/household/me/wallet');
      wallet = WalletData.fromJson(res);
    } finally {
      loadingWallet = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile() async {
    loadingProfile = true;
    notifyListeners();
    try {
      final res = await api.get('/api/v1/household/me/profile');
      profile = ProfileData.fromJson(res);
      cachedHouseQr = profile!.houseQrCode;
      cachedHouseName = profile!.fullName;
      cachedHouseAddress = profile!.addressLine1;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedQrKey, cachedHouseQr!);
      await prefs.setString(_cachedNameKey, cachedHouseName!);
      await prefs.setString(_cachedAddrKey, cachedHouseAddress!);
    } finally {
      loadingProfile = false;
      notifyListeners();
    }
  }

  Future<RescheduleSlots> fetchRescheduleSlots() async {
    final res = await api.get('/api/v1/household/me/pickups/slots');
    return RescheduleSlots.fromJson(res);
  }

  Future<void> confirmAvailability(int scheduleId) async {
    await api.post('/api/v1/household/me/pickups/$scheduleId/confirm-availability');
    _safeRefresh(() => fetchDashboard());
  }

  Future<void> reschedulePickup({
    required int scheduleId,
    required DateTime newDate,
    required String timeSlot,
    String? note,
  }) async {
    await api.post(
      '/api/v1/household/me/pickups/$scheduleId/reschedule',
      body: {
        'newDate': DateFormat('yyyy-MM-dd').format(newDate),
        'timeSlot': timeSlot,
        'note': note?.trim(),
      },
    );
    _safeRefresh(() => fetchDashboard());
  }

  Future<VoucherItem> redeemVoucher({required RewardPartner partner, required int tokensToSpend}) async {
    final res = await api.post(
      '/api/v1/household/me/vouchers/redeem',
      body: {
        'partnerId': partner.id,
        'tokensToSpend': tokensToSpend,
      },
    );
    final voucher = VoucherItem.fromJson(res);
    // Refresh wallet/dashboard/profile/vouchers safely in background so a slow
    // refresh never hides the generated voucher QR or triggers a duplicate spend.
    _safeRefresh(() => Future.wait([
          fetchWallet(),
          fetchDashboard(),
          fetchProfile(),
          fetchVouchers(),
        ]));
    return voucher;
  }

  void _safeRefresh(Future<dynamic> Function() action) {
    action().catchError((_) {});
  }

  Future<void> fetchVouchers() async {
    final res = await api.get('/api/v1/household/me/vouchers');
    if (res is List) {
      vouchers = res.map((e) => VoucherItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<List<WalletTransaction>> fetchAllTransactions() async {
    final res = await api.get('/api/v1/household/me/wallet/transactions');
    if (res is List) {
      return res.map((e) => WalletTransaction.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> fetchNotifications() async {
    final res = await api.get('/api/v1/household/me/notifications');
    if (res is List) {
      notifications = res.map((e) => AppNotificationItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> markNotificationRead(int id) async {
    await api.patch('/api/v1/household/me/notifications/$id/read');
    await Future.wait([fetchNotifications(), fetchDashboard()]);
  }

  Future<void> markAllNotificationsRead() async {
    await api.patch('/api/v1/household/me/notifications/read-all');
    await Future.wait([fetchNotifications(), fetchDashboard()]);
  }

  Future<SupportOverview> fetchSupport() async {
    final res = await api.get('/api/v1/household/me/support');
    return SupportOverview.fromJson(res);
  }

  Future<SupportTicket> createSupportTicket(String subject, String message) async {
    final res = await api.post(
      '/api/v1/household/me/support/tickets',
      body: {'subject': subject.trim(), 'message': message.trim()},
    );
    return SupportTicket.fromJson(res);
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await api.post(
      '/api/v1/auth/change-password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<FeeOverview> fetchFees() async {
    final res = await api.get('/api/v1/household/me/fees');
    return FeeOverview.fromJson(res);
  }

  String? _extractRoleFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is Map && payload['role'] != null) {
        return payload['role'].toString().toUpperCase();
      }
    } catch (_) {}
    return null;
  }

  // ---- Worker App APIs ----
  Future<void> refreshWorkerAll() async {
    await Future.wait([
      fetchWorkerDashboard(),
      fetchWorkerCalendar(),
      fetchWorkerMessages(),
      fetchWorkerProfile(),
    ]);
  }

  Future<void> fetchWorkerDashboard() async {
    final res = await api.get('/api/v1/worker/me/dashboard');
    workerDashboard = WorkerDashboard.fromJson(res);
    lang = workerDashboard!.preferredLanguage == 'ml' ? 'ml' : 'en';
    notifyListeners();
  }

  Future<void> fetchWorkerBonuses() async {
    final res = await api.get('/api/v1/worker/me/bonuses');
    workerBonuses = WorkerBonusSummary.fromJson(res);
    notifyListeners();
  }

  Future<void> fetchWorkerHistory({String filter = 'ALL'}) async {
    final res = await api.get('/api/v1/worker/me/history?filter=$filter');
    if (res is List) {
      workerHistory = res.map((e) => WorkerHistoryItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> fetchWorkerCalendar() async {
    final res = await api.get('/api/v1/worker/me/calendar');
    workerCalendar = WorkerCalendarData.fromJson(res);
    notifyListeners();
  }

  Future<void> fetchWorkerMessages() async {
    final res = await api.get('/api/v1/worker/me/messages');
    if (res is List) {
      workerMessages = res.map((e) => WorkerMessageItem.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> fetchWorkerProfile() async {
    final res = await api.get('/api/v1/worker/me/profile');
    workerProfile = WorkerProfile.fromJson(res);
    notifyListeners();
  }

  Future<int> sendWorkerBroadcast({
    required String pickupDate,
    required String timeSlot,
    required String message,
    String? note,
    bool includeMalayalam = true,
  }) async {
    final res = await api.post('/api/v1/worker/me/broadcast', body: {
      'pickupDate': pickupDate,
      'timeSlot': timeSlot,
      'message': message,
      'note': note,
      'includeMalayalam': includeMalayalam,
    });
    _safeRefresh(() => fetchWorkerMessages());
    return (res['householdsNotified'] ?? 0) as int;
  }

  Future<WorkerHouseholdScan> scanHouseQr(String houseQrCode) async {
    final res = await api.get('/api/v1/worker/me/households/${Uri.encodeComponent(houseQrCode.trim())}');
    return WorkerHouseholdScan.fromJson(res);
  }

  Future<CollectWasteResult> submitWorkerCollection({
    required String houseQrCode,
    required int bottleCount,
    required int coverCount,
    String? sackType,
    double? aiEstimatedKg,
    double? actualWeightKg,
    bool hasScaleProof = false,
    String? note,
  }) async {
    final res = await api.post('/api/v1/worker/me/collect', body: {
      'houseQrCode': houseQrCode.trim(),
      'bottleCount': bottleCount,
      'coverCount': coverCount,
      'sackType': sackType,
      'aiEstimatedKg': aiEstimatedKg,
      'actualWeightKg': actualWeightKg,
      'hasScaleProof': hasScaleProof,
      'note': note,
    });
    _safeRefresh(() => refreshWorkerAll());
    return CollectWasteResult.fromJson(res);
  }
}
