import 'package:material_ui/material_ui.dart';

import '../auth/data/auth_repository.dart';
import '../auth/models/auth_models.dart';
import 'models/user_profile.dart';
import 'theme/profile_theme.dart';
import 'widgets/profile_section_card.dart';

/// Odoo-inspired Profile screen connected to `/api/sales/profile` and `/api/sales/logout`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.session,
    this.authService,
    this.onSessionUpdated,
    this.onLogout,
    this.appVersion = '1.0.0',
  });

  final AuthSession? session;
  final AuthService? authService;
  final ValueChanged<AuthSession>? onSessionUpdated;
  final Future<void> Function()? onLogout;
  final String appVersion;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfile _profile;
  bool _isLoggingOut = false;
  bool _isSwitchingCompany = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _profile = UserProfile.fromSession(widget.session);
    if (widget.authService != null && widget.session != null) {
      _refreshProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session?.username != widget.session?.username ||
        oldWidget.session?.database != widget.session?.database ||
        oldWidget.session?.serverUrl != widget.session?.serverUrl ||
        oldWidget.session?.displayName != widget.session?.displayName ||
        oldWidget.session?.companyId != widget.session?.companyId) {
      _profile = UserProfile.fromSession(widget.session);
    }
  }

  Future<void> _refreshProfile() async {
    final AuthService? authService = widget.authService;
    if (authService == null) {
      return;
    }

    setState(() {
      _errorMessage = null;
    });

    try {
      final AuthSession updatedSession = await authService.fetchProfile();
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = UserProfile.fromSession(updatedSession);
      });
      widget.onSessionUpdated?.call(updatedSession);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
      });
    }
  }

  Future<void> _switchCompany(int companyId) async {
    final AuthService? authService = widget.authService;
    if (authService == null ||
        _isSwitchingCompany ||
        companyId == _profile.companyId) {
      return;
    }

    setState(() {
      _isSwitchingCompany = true;
      _errorMessage = null;
    });

    try {
      final AuthSession updatedSession =
          await authService.switchCompany(companyId);
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = UserProfile.fromSession(updatedSession);
        _isSwitchingCompany = false;
      });
      widget.onSessionUpdated?.call(updatedSession);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Switched company to ${updatedSession.companyName}'),
          backgroundColor: ProfileTheme.primaryTeal,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.toString();
        _isSwitchingCompany = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) {
      return;
    }
    setState(() {
      _isLoggingOut = true;
    });
    try {
      if (widget.onLogout != null) {
        await widget.onLogout!();
      } else if (widget.authService != null) {
        await widget.authService!.logout();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileTheme.backgroundSoft,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: RefreshIndicator(
              color: ProfileTheme.primaryTeal,
              onRefresh: _refreshProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Profile',
                            style: TextStyle(
                              color: ProfileTheme.textDark,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_errorMessage != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ProfileTheme.errorSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ProfileTheme.errorRed.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: ProfileTheme.errorRed,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                    _buildProfileHeaderCard(),
                    const SizedBox(height: 14),
                    _buildPersonalInformationCard(),
                    const SizedBox(height: 14),
                    _buildAccountInformationCard(),
                    if (_profile.allowedCompanies.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildCompaniesCard(),
                    ],
                    const SizedBox(height: 14),
                    _buildAboutCard(),
                    const SizedBox(height: 18),
                    _buildLogoutButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard() {
    final String displayName = _profile.fullName.isNotEmpty
        ? _profile.fullName
        : 'User Profile';
    final String displayEmail = _profile.email.isNotEmpty
        ? _profile.email
        : 'Email not provided';
    final String displayRole = _profile.jobPosition.isNotEmpty
        ? _profile.jobPosition
        : 'Role not specified';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ProfileTheme.cardWhite,
        borderRadius: BorderRadius.circular(ProfileTheme.cardRadius),
        border: Border.all(color: ProfileTheme.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ProfileTheme.primaryTealTint,
              shape: BoxShape.circle,
              border: Border.all(
                color: ProfileTheme.primaryTeal.withValues(alpha: 0.25),
              ),
            ),
            child: const Icon(
              Icons.person_outline,
              color: ProfileTheme.primaryTeal,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ProfileTheme.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  displayEmail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ProfileTheme.textMuted,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ProfileTheme.primaryTealTint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    displayRole,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ProfileTheme.primaryTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformationCard() {
    return ProfileSectionCard(
      title: 'Personal Information',
      children: [
        ProfileDetailRow(
          icon: Icons.person_outline,
          label: 'Full Name',
          value: _profile.fullName,
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.email_outlined,
          label: 'Email',
          value: _profile.email,
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.phone_outlined,
          label: 'Phone Number',
          value: _profile.phoneNumber,
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.badge_outlined,
          label: 'Job Position',
          value: _profile.jobPosition,
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.business_outlined,
          label: 'Active Company',
          value: _profile.companyName,
        ),
      ],
    );
  }

  Widget _buildAccountInformationCard() {
    return ProfileSectionCard(
      title: 'Account Information',
      children: [
        ProfileDetailRow(
          icon: Icons.account_circle_outlined,
          label: 'Username',
          value: _profile.username,
          placeholder: 'Not available',
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.storage_outlined,
          label: 'Database',
          value: _profile.database,
          placeholder: 'Not available',
        ),
        const Divider(height: 1, color: ProfileTheme.backgroundSoft),
        ProfileDetailRow(
          icon: Icons.dns_outlined,
          label: 'Server URL',
          value: _profile.serverUrl,
          placeholder: 'Not available',
        ),
      ],
    );
  }

  Widget _buildCompaniesCard() {
    return ProfileSectionCard(
      title: 'Allowed Companies',
      children: _profile.allowedCompanies.map((AllowedCompany company) {
        final bool isActive = company.id == _profile.companyId || company.isCurrent;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: Icon(
            isActive ? Icons.check_circle : Icons.apartment_outlined,
            color: isActive ? ProfileTheme.primaryTeal : ProfileTheme.textMuted,
            size: 20,
          ),
          title: Text(
            company.name,
            style: TextStyle(
              color: isActive ? ProfileTheme.primaryTeal : ProfileTheme.textDark,
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          trailing: Text(
            company.currencySymbol,
            style: const TextStyle(
              color: ProfileTheme.textMuted,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: (_isSwitchingCompany || isActive || widget.authService == null)
              ? null
              : () => _switchCompany(company.id),
        );
      }).toList(),
    );
  }

  Widget _buildAboutCard() {
    return ProfileSectionCard(
      title: 'About',
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: ProfileTheme.backgroundSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ProfileTheme.borderSubtle),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 96,
                  maxHeight: 54,
                ),
                child: Image.asset(
                  ProfileTheme.logoAsset,
                  key: const Key('profile_brand_logo'),
                  fit: BoxFit.contain,
                  semanticLabel: 'Aura Luxe logo',
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aura Luxe',
                    style: TextStyle(
                      color: ProfileTheme.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Version ${widget.appVersion}',
                    style: const TextStyle(
                      color: ProfileTheme.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Odoo-inspired ERP Mobile Application',
                    style: TextStyle(
                      color: ProfileTheme.textMuted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        key: const Key('profile_logout_button'),
        onPressed: _isLoggingOut ? null : _handleLogout,
        style: OutlinedButton.styleFrom(
          backgroundColor: ProfileTheme.cardWhite,
          foregroundColor: ProfileTheme.errorRed,
          side: BorderSide(
            color: ProfileTheme.errorRed.withValues(alpha: 0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: _isLoggingOut
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ProfileTheme.errorRed,
                ),
              )
            : const Icon(Icons.logout_outlined, size: 20),
        label: Text(
          _isLoggingOut ? 'Signing out...' : 'Logout',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
