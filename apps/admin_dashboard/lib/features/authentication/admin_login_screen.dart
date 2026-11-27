import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../core/providers/admin_providers.dart';

/// Screen 1: Admin Login (`/login`) — Split dark urban command branding and
/// empty credential form (zero pre-filled fake credentials).
class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String _selectedRole = 'Admin';
  String? _selectedStateCode;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final state = _selectedStateCode != null
          ? OfflineIndiaPinLookupService.stateByCode(_selectedStateCode!)
          : null;
      await ref
          .read(adminAuthProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            displayName: _nameController.text.trim(),
            role: _selectedRole,
            municipalityName: state != null
                ? '${state.name} Command'
                : 'All India Command',
          );
      if (!mounted) return;
      final target =
          widget.redirectTo != null &&
              widget.redirectTo!.isNotEmpty &&
              widget.redirectTo != '/login'
          ? widget.redirectTo!
          : '/dashboard';
      context.go(target);
    } on ArgumentError catch (err) {
      setState(() => _errorMessage = err.message.toString());
    } catch (err) {
      setState(() => _errorMessage = err.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CityFixColors.primaryBg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 920;

          if (isWide) {
            return Row(
              children: <Widget>[
                const Expanded(
                  flex: 11,
                  child: _LoginHeroPane(isCompact: false),
                ),
                Expanded(
                  flex: 9,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(CityFixSpacing.xxl),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: _buildLoginCard(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: <Widget>[
                const _LoginHeroPane(isCompact: true),
                Padding(
                  padding: const EdgeInsets.all(CityFixSpacing.lg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: _buildLoginCard(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginCard() {
    return CityFixCard(
      padding: const EdgeInsets.all(CityFixSpacing.xl),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Administrator Sign In',
              style: CityFixTypography.headlineLarge,
            ),
            const SizedBox(height: CityFixSpacing.xxs),
            const Text(
              'Authenticate to access municipal issue queues, Pan-India priority maps, and SLA analytics.',
              style: CityFixTypography.bodyMedium,
            ),
            const SizedBox(height: CityFixSpacing.lg),

            if (_errorMessage != null) ...<Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(CityFixSpacing.sm),
                decoration: BoxDecoration(
                  color: CityFixColors.tint(CityFixColors.critical, 0.14),
                  borderRadius: CityFixRadii.inputRadius,
                  border: Border.all(
                    color: CityFixColors.borderTint(
                      CityFixColors.critical,
                      0.4,
                    ),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      CityFixIcons.error,
                      size: 18,
                      color: CityFixColors.critical,
                    ),
                    const SizedBox(width: CityFixSpacing.xs),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: CityFixTypography.bodySmall.copyWith(
                          color: CityFixColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CityFixSpacing.md),
            ],

            CityFixTextField(
              key: const ValueKey<String>('admin_login_email'),
              controller: _emailController,
              label: 'Municipal Email',
              hintText: 'Enter official email address',
              prefixIcon: CityFixIcons.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final trimmed = (value ?? '').trim();
                if (trimmed.isEmpty || !trimmed.contains('@')) {
                  return 'Enter a valid municipal email address';
                }
                return null;
              },
            ),
            const SizedBox(height: CityFixSpacing.md),

            CityFixTextField(
              key: const ValueKey<String>('admin_login_password'),
              controller: _passwordController,
              label: 'Password',
              hintText: 'Enter password (min 6 characters)',
              prefixIcon: CityFixIcons.lock,
              obscureText: _obscurePassword,
              suffixIcon: _obscurePassword
                  ? CityFixIcons.visibility
                  : CityFixIcons.visibilityOff,
              onSuffixTap: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => _handleSignIn(),
              validator: (value) {
                if ((value ?? '').trim().length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: CityFixSpacing.md),

            CityFixTextField(
              key: const ValueKey<String>('admin_login_name'),
              controller: _nameController,
              label: 'Operator Display Name (Optional)',
              hintText: 'Enter display name for audit logs',
              prefixIcon: CityFixIcons.profile,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: CityFixSpacing.md),

            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Role',
                        style: CityFixTypography.labelMedium.copyWith(
                          color: CityFixColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: CityFixSpacing.xs),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedRole,
                        isExpanded: true,
                        dropdownColor: CityFixColors.cardBg,
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem(
                            value: 'Admin',
                            child: Text('Admin'),
                          ),
                          DropdownMenuItem(
                            value: 'Dispatcher',
                            child: Text('Dispatcher'),
                          ),
                          DropdownMenuItem(
                            value: 'Inspector',
                            child: Text('Inspector'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedRole = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: CityFixSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Jurisdiction',
                        style: CityFixTypography.labelMedium.copyWith(
                          color: CityFixColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: CityFixSpacing.xs),
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedStateCode,
                        isExpanded: true,
                        dropdownColor: CityFixColors.cardBg,
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All India'),
                          ),
                          ...OfflineIndiaPinLookupService.allStates.map(
                            (state) => DropdownMenuItem<String?>(
                              value: state.code,
                              child: Text(
                                '${state.name} (${state.code})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedStateCode = value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: CityFixSpacing.lg),

            CityFixButton(
              label: 'Sign In to Command Center',
              isExpanded: true,
              size: CityFixButtonSize.large,
              icon: Icons.login_rounded,
              isLoading: _isSubmitting,
              onPressed: _handleSignIn,
            ),
            const SizedBox(height: CityFixSpacing.md),

            Container(
              padding: const EdgeInsets.all(CityFixSpacing.sm),
              decoration: BoxDecoration(
                color: CityFixColors.secondaryBg,
                borderRadius: CityFixRadii.inputRadius,
                border: Border.all(color: CityFixColors.border),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    AppConfig.isFirebaseRuntimeConnected
                        ? Icons.verified_user_rounded
                        : Icons.shield_outlined,
                    size: 16,
                    color: AppConfig.isFirebaseRuntimeConnected
                        ? CityFixColors.success
                        : CityFixColors.primaryAccent,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Expanded(
                    child: Text(
                      AppConfig.isFirebaseRuntimeConnected
                          ? 'Firebase Authentication connected.'
                          : 'Not Connected — UI Phase / Ready for Firebase Configuration. No credentials are pre-filled.',
                      style: CityFixTypography.labelSmall.copyWith(
                        color: CityFixColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHeroPane extends StatelessWidget {
  const _LoginHeroPane({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CityFixColors.govNavyHeader,
        border: Border(right: BorderSide(color: CityFixColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isCompact
            ? MainAxisAlignment.start
            : MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CityFixTricolourStrip(height: 4),
              Padding(
                padding: EdgeInsets.all(
                  isCompact ? CityFixSpacing.lg : CityFixSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixBrandHeader(
                      logoSize: 44,
                      wordmarkFontSize: 28,
                      onDark: true,
                      tagline: 'MUNICIPAL GOVERNANCE PORTAL • INDIA',
                    ),
                    SizedBox(
                      height: isCompact
                          ? CityFixSpacing.md
                          : CityFixSpacing.xxl,
                    ),
                    Text(
                      'Pan-India Municipal Operations Command Center',
                      style:
                          (isCompact
                                  ? CityFixTypography.headlineMedium
                                  : CityFixTypography.displaySmall)
                              .copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    Text(
                      'Real-time civic infrastructure triage, PIN-code priority intelligence, and SLA operations across India.',
                      style: CityFixTypography.bodyMedium.copyWith(
                        color: const Color(0xFFCBD5E1),
                      ),
                    ),
                    if (!isCompact) ...<Widget>[
                      const SizedBox(height: CityFixSpacing.xl),
                      const _LoginCapabilityRow(
                        icon: Icons.public_rounded,
                        title: 'All 28 States & 8 Union Territories',
                        subtitle:
                            'Filter operations down to municipal cities and 6-digit Indian PIN codes.',
                      ),
                      const SizedBox(height: CityFixSpacing.md),
                      const _LoginCapabilityRow(
                        icon: CityFixIcons.intelligence,
                        title: 'City Priority Intelligence',
                        subtitle:
                            'Analyze critical density hotspots, severity clusters, and category heatmaps.',
                      ),
                      const SizedBox(height: CityFixSpacing.md),
                      const _LoginCapabilityRow(
                        icon: CityFixIcons.issues,
                        title: 'Audited Resolution Lifecycle',
                        subtitle:
                            'Assign departments, record status transitions, and export operational reports.',
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          CityFixSkylineArt(
            height: isCompact ? 72 : 124,
            wireframeOpacity: 0.28,
            backgroundColor: CityFixColors.govNavyHeader,
          ),
        ],
      ),
    );
  }
}

class _LoginCapabilityRow extends StatelessWidget {
  const _LoginCapabilityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: CityFixRadii.badgeRadius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(width: CityFixSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: CityFixTypography.titleSmall.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: CityFixTypography.bodySmall.copyWith(
                  color: const Color(0xFFCBD5E1),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
