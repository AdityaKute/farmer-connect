import 'package:material_ui/material_ui.dart';
import '../api/api_error.dart';
import '../api/dio_client.dart';
import '../api/token_storage.dart';

class FarmerUser {
  const FarmerUser({
    required this.id,
    required this.name,
    required this.mobile,
    required this.role,
    required this.status,
    this.fullName,
    this.district,
    this.taluka,
    this.village,
    this.crops,
    this.landAcres,
    this.irrigation,
    this.onboardingCompleted,
  });

  factory FarmerUser.fromJson(Map<String, dynamic> json) {
    final landRaw = json['landAcres'] ?? json['land_acres'];
    final onboardingRaw =
        json['onboardingCompleted'] ?? json['onboarding_completed'];
    final rawFull = (json['fullName'] ?? json['full_name'])?.toString();
    return FarmerUser(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      fullName: rawFull,
      mobile: (json['mobile'] ?? '').toString(),
      role: (json['role'] ?? 'FARMER').toString().toUpperCase(),
      status: (json['status'] ?? 'ACTIVE').toString().toUpperCase(),
      district: json['district']?.toString(),
      taluka: json['taluka']?.toString(),
      village: json['village']?.toString(),
      crops: json['crops']?.toString(),
      landAcres:
          landRaw is num ? landRaw.toDouble() : double.tryParse('$landRaw'),
      irrigation: json['irrigation']?.toString(),
      onboardingCompleted: onboardingRaw is bool ? onboardingRaw : null,
    );
  }

  final String id;
  final String name;
  final String? fullName;
  final String mobile;
  final String role;
  final String status;
  final String? district;
  final String? taluka;
  final String? village;
  final String? crops;
  final double? landAcres;
  final String? irrigation;
  final bool? onboardingCompleted;

  bool get isFarmer => role == 'FARMER';
  bool get isAdmin => role == 'ADMIN';

  bool get needsOnboarding {
    if (!isFarmer) return false;
    if (onboardingCompleted != null) return !onboardingCompleted!;
    final effectiveName = (fullName ?? name).trim();
    return effectiveName.isEmpty ||
        effectiveName.startsWith('User ') ||
        district == null ||
        district!.trim().isEmpty ||
        taluka == null ||
        taluka!.trim().isEmpty ||
        village == null ||
        village!.trim().isEmpty;
  }

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'रा';
    return parts
        .take(2)
        .map((p) => String.fromCharCode(p.runes.first))
        .join()
        .toUpperCase();
  }

  FarmerUser copyWith({
    String? name,
    String? district,
    String? taluka,
    String? village,
    String? crops,
    double? landAcres,
    String? irrigation,
    bool? onboardingCompleted,
  }) {
    return FarmerUser(
      id: id,
      name: name ?? this.name,
      mobile: mobile,
      role: role,
      status: status,
      district: district ?? this.district,
      taluka: taluka ?? this.taluka,
      village: village ?? this.village,
      crops: crops ?? this.crops,
      landAcres: landAcres ?? this.landAcres,
      irrigation: irrigation ?? this.irrigation,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

/// Manages Farmer authentication session cleanly without third-party state deps.
class AuthStore extends ChangeNotifier {
  AuthStore._() {
    DioClient.instance.onSessionExpired = _handleExpired;
  }

  static final AuthStore instance = AuthStore._();

  FarmerUser? _user;
  bool _restoring = true;
  bool _pendingRegistration = false;
  bool _onboardingWizardActive = false;
  bool _sessionExpiredNotice = false;

  FarmerUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isRestoring => _restoring;
  bool get pendingRegistration => _pendingRegistration;
  bool get onboardingWizardActive => _onboardingWizardActive;
  bool get sessionExpiredNotice => _sessionExpiredNotice;

  void clearSessionExpiredNotice() {
    if (_sessionExpiredNotice) {
      _sessionExpiredNotice = false;
      notifyListeners();
    }
  }

  void beginOnboardingWizard() {
    if (!_onboardingWizardActive) {
      _onboardingWizardActive = true;
      notifyListeners();
    }
  }

  Future<int?> readOnboardingStep() {
    return TokenStorage.instance.readOnboardingStep(_user?.id ?? '');
  }

  Future<void> saveOnboardingStep(int step) {
    return TokenStorage.instance.saveOnboardingStep(_user?.id ?? '', step);
  }

  Future<void> finishOnboardingWizard() async {
    final uid = _user?.id ?? '';
    if (uid.isNotEmpty) {
      await TokenStorage.instance.clearOnboardingStep(uid);
    }
    _pendingRegistration = false;
    _onboardingWizardActive = false;
    notifyListeners();
  }

  void _handleExpired() {
    if (_user != null || _pendingRegistration || _onboardingWizardActive) {
      _user = null;
      _pendingRegistration = false;
      _onboardingWizardActive = false;
      _sessionExpiredNotice = true;
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    _restoring = true;
    notifyListeners();
    try {
      final token = await TokenStorage.instance.readAccessToken();
      if (token == null || token.isEmpty) {
        _user = null;
        _restoring = false;
        notifyListeners();
        return;
      }
      final res = await DioClient.instance.dio
          .get<Map<String, dynamic>>('/api/auth/me');
      if (res.data != null) {
        final loaded = FarmerUser.fromJson(res.data!);
        if ((!loaded.isFarmer && !loaded.isAdmin) ||
            loaded.status == 'SUSPENDED') {
          await TokenStorage.instance.clear();
          _user = null;
        } else {
          _user = loaded;
        }
      } else {
        _user = null;
      }
    } catch (_) {
      await TokenStorage.instance.clear();
      _user = null;
    } finally {
      _restoring = false;
      notifyListeners();
    }
  }

  Future<String?> requestOtp(String mobile) async {
    _sessionExpiredNotice = false;
    return DioClient.instance.guard(() async {
      final res = await DioClient.instance.dio.post<Map<String, dynamic>>(
        '/api/auth/otp/request',
        data: {'mobile': mobile.trim()},
      );
      return res.data?['developmentOtp']?.toString();
    });
  }

  Future<FarmerUser> verifyOtp(String mobile, String otp) async {
    _sessionExpiredNotice = false;
    return DioClient.instance.guard(() async {
      final res = await DioClient.instance.dio.post<Map<String, dynamic>>(
        '/api/auth/otp/verify',
        data: {'mobile': mobile.trim(), 'otp': otp.trim()},
      );
      final data = res.data ?? <String, dynamic>{};
      final verifiedUser = FarmerUser.fromJson(data);
      if (verifiedUser.status == 'SUSPENDED') {
        await TokenStorage.instance.clear();
        throw const ApiError(
          code: 'ACCOUNT_SUSPENDED',
          message: 'Account suspended',
          statusCode: 403,
        );
      }
      if (!verifiedUser.isFarmer && !verifiedUser.isAdmin) {
        throw const ApiError(
          code: 'ROLE_REMOVED',
          message: 'Role removed',
          statusCode: 403,
        );
      }
      final token = (data['token'] ?? '').toString();
      final refresh = data['refreshToken']?.toString();
      await TokenStorage.instance.saveTokens(
        accessToken: token,
        refreshToken: refresh,
      );
      final isNew = verifiedUser.isFarmer &&
          (data['isNewUser'] == true || verifiedUser.needsOnboarding);
      _user = verifiedUser;
      _pendingRegistration = isNew;
      notifyListeners();
      return verifiedUser;
    });
  }

  Future<FarmerUser> registerFarmer({
    required String name,
    required String mobile,
    required String district,
    required String taluka,
    String? village,
    String? crops,
    double? landAcres,
    String? irrigation,
  }) async {
    return DioClient.instance.guard(() async {
      final res = await DioClient.instance.dio.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'mobile': mobile.trim(),
          'district': district.trim(),
          'taluka': taluka.trim(),
          if (village != null && village.trim().isNotEmpty)
            'village': village.trim(),
          if (crops != null && crops.trim().isNotEmpty) 'crops': crops.trim(),
          if (landAcres != null) 'landAcres': landAcres,
          if (irrigation != null && irrigation.trim().isNotEmpty)
            'irrigation': irrigation.trim(),
        },
      );
      final data = res.data ?? <String, dynamic>{};
      final token = (data['token'] ?? '').toString();
      if (token.isNotEmpty) {
        await TokenStorage.instance.saveTokens(accessToken: token);
      }
      final userJson = (data['user'] as Map<String, dynamic>?) ?? data;
      final saved = FarmerUser.fromJson(userJson);
      _user = saved;
      _pendingRegistration = false;
      notifyListeners();
      return saved;
    });
  }

  Future<FarmerUser> patchProfileField(Map<String, dynamic> fields) async {
    return DioClient.instance.guard(() async {
      final res = await DioClient.instance.dio.patch<Map<String, dynamic>>(
        '/api/farmer/profile',
        data: fields,
      );
      final updated = FarmerUser.fromJson(res.data ?? <String, dynamic>{});
      _user = updated;
      if (updated.onboardingCompleted == true) {
        _pendingRegistration = false;
      }
      notifyListeners();
      return updated;
    });
  }

  Future<FarmerUser> updateProfile({
    required String name,
    String? district,
    String? taluka,
    String? village,
    String? crops,
    double? landAcres,
    String? irrigation,
  }) async {
    return DioClient.instance.guard(() async {
      final res = await DioClient.instance.dio.put<Map<String, dynamic>>(
        '/api/farmer/profile',
        data: {
          'name': name.trim(),
          if (district != null) 'district': district.trim(),
          if (taluka != null) 'taluka': taluka.trim(),
          if (village != null) 'village': village.trim(),
          if (crops != null) 'crops': crops.trim(),
          if (landAcres != null) 'landAcres': landAcres,
          if (irrigation != null) 'irrigation': irrigation.trim(),
        },
      );
      final updated = FarmerUser.fromJson(res.data ?? <String, dynamic>{});
      _user = updated;
      notifyListeners();
      return updated;
    });
  }

  Future<void> logout() async {
    try {
      await DioClient.instance.dio.post<dynamic>('/api/auth/logout');
    } catch (_) {}
    await TokenStorage.instance.clear();
    _user = null;
    _pendingRegistration = false;
    _onboardingWizardActive = false;
    _sessionExpiredNotice = false;
    notifyListeners();
  }

  void setSessionForTest(
    FarmerUser? user, {
    bool pendingRegistration = false,
    bool sessionExpiredNotice = false,
  }) {
    _user = user;
    _pendingRegistration = pendingRegistration;
    _onboardingWizardActive = false;
    _sessionExpiredNotice = sessionExpiredNotice;
    _restoring = false;
    notifyListeners();
  }
}

class AuthScope extends InheritedNotifier<AuthStore> {
  const AuthScope({
    super.key,
    required AuthStore store,
    required super.child,
  }) : super(notifier: store);

  static AuthStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope not found in widget tree');
    return scope!.notifier!;
  }
}
