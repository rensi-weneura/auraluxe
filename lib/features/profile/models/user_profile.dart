import '../../auth/models/auth_models.dart';

/// Read-only user profile state hydrated from [AuthSession] and `GET /api/sales/profile`.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.jobPosition,
    required this.companyName,
    required this.companyId,
    required this.allowedCompanies,
    required this.isManager,
    required this.username,
    required this.database,
    required this.serverUrl,
  });

  factory UserProfile.fromSession(AuthSession? session) {
    final String username = session?.username.trim() ?? '';
    final String rawEmail = session?.email.trim() ?? '';
    final String derivedEmail =
        rawEmail.isNotEmpty ? rawEmail : (username.contains('@') ? username : '');
    final String roleLabel =
        (session?.isAdmin ?? false)
            ? 'Administrator'
            : ((session?.isManager ?? false) ? 'Sales Manager' : '');

    return UserProfile(
      fullName: session?.displayName.trim() ?? '',
      email: derivedEmail,
      phoneNumber: session?.phone.trim() ?? '',
      jobPosition: roleLabel,
      companyName: session?.companyName.trim() ?? '',
      companyId: session?.companyId ?? 0,
      allowedCompanies: session?.allowedCompanies ?? const <AllowedCompany>[],
      isManager: session?.isManager ?? false,
      username: username,
      database: session?.database.trim() ?? '',
      serverUrl: session?.serverUrl.trim() ?? '',
    );
  }

  final String fullName;
  final String email;
  final String phoneNumber;
  final String jobPosition;
  final String companyName;
  final int companyId;
  final List<AllowedCompany> allowedCompanies;
  final bool isManager;
  final String username;
  final String database;
  final String serverUrl;
}
