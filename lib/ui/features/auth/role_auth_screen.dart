import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Role-based Sign In & Create Account screens for Family, Volunteer, and RWA Admin.
class RoleAuthScreen extends StatefulWidget {
  const RoleAuthScreen({
    super.key,
    required this.repository,
    required this.speechService,
    required this.initialRole,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;
  final AppRole initialRole;

  @override
  State<RoleAuthScreen> createState() => _RoleAuthScreenState();
}

class _RoleAuthScreenState extends State<RoleAuthScreen> {
  late AppRole _selectedRole;
  bool _isCreateMode = false;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailOrPhoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController(
    text: 'Green Park Block C, Ward 12',
  );
  final TextEditingController _kycSummaryCtrl = TextEditingController(
    text: 'College ID & Aadhaar Verified',
  );

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _prefillForRole(_selectedRole);
  }

  void _prefillForRole(AppRole role) {
    if (role == AppRole.child) {
      _nameCtrl.text = 'Meera (Daughter)';
      _emailOrPhoneCtrl.text = 'meera.bengaluru@example.com';
    } else if (role == AppRole.volunteer) {
      _nameCtrl.text = 'Riya Menon';
      _emailOrPhoneCtrl.text = '+91 98455 11229';
    } else {
      _nameCtrl.text = 'Secretary Suresh Nair';
      _emailOrPhoneCtrl.text = 'ward12.rwa@wecare.org';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailOrPhoneCtrl.dispose();
    _passwordCtrl.dispose();
    _addressCtrl.dispose();
    _kycSummaryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVolunteer = _selectedRole == AppRole.volunteer;
    final isAdmin = _selectedRole == AppRole.admin;
    final isChild = _selectedRole == AppRole.child;

    return Scaffold(
      backgroundColor: WeCareColors.warmIvory,
      body: SafeArea(
        child: Column(
          children: [
            SeniorSubPageHeader(
              title: isChild
                  ? 'Family Caregiver Portal'
                  : isVolunteer
                      ? 'Youth Volunteer Onboarding'
                      : 'Ward RWA Admin Login',
              onBackHome: () =>
                  widget.repository.setAuthStage(AuthEntryStage.welcome),
              speechService: widget.speechService,
              localeCode: widget.repository.localeCode,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isChild)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 56),
                              child: ChoiceChip(
                                selected: isVolunteer,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedRole = AppRole.volunteer;
                                    _prefillForRole(_selectedRole);
                                  });
                                },
                                label: const Text('Youth Volunteer'),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 56),
                              child: ChoiceChip(
                                selected: isAdmin,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedRole = AppRole.admin;
                                    _prefillForRole(_selectedRole);
                                  });
                                },
                                label: const Text('Ward RWA Admin'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton(
                          onPressed: () => setState(() => _isCreateMode = false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !_isCreateMode
                                ? WeCareColors.calmIndigo
                                : WeCareColors.cardWhite,
                            foregroundColor: !_isCreateMode
                                ? Colors.white
                                : WeCareColors.charcoalInk,
                            side: const BorderSide(
                              color: WeCareColors.calmIndigo,
                            ),
                          ),
                          child: const Text('Sign In'),
                        ),
                        ElevatedButton(
                          onPressed: () => setState(() => _isCreateMode = true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isCreateMode
                                ? WeCareColors.calmIndigo
                                : WeCareColors.cardWhite,
                            foregroundColor: _isCreateMode
                                ? Colors.white
                                : WeCareColors.charcoalInk,
                            side: const BorderSide(
                              color: WeCareColors.calmIndigo,
                            ),
                          ),
                          child: const Text('Create Account'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: WeCareDecorations.calmCard(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isCreateMode) ...[
                            TextField(
                              controller: _nameCtrl,
                              style: const TextStyle(fontSize: 18),
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: _emailOrPhoneCtrl,
                            style: const TextStyle(fontSize: 18),
                            decoration: InputDecoration(
                              labelText:
                                  isAdmin ? 'Ward Official Email' : 'Email / Phone',
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (isAdmin || _isCreateMode) ...[
                            TextField(
                              controller: _passwordCtrl,
                              obscureText: true,
                              style: const TextStyle(fontSize: 18),
                              decoration: InputDecoration(
                                labelText: isAdmin
                                    ? 'Password / 2FA Code'
                                    : 'Create Passcode (Optional for Demo)',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (isVolunteer && _isCreateMode) ...[
                            TextField(
                              controller: _addressCtrl,
                              style: const TextStyle(fontSize: 18),
                              decoration: const InputDecoration(
                                labelText: 'Colony / Flat Address',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _kycSummaryCtrl,
                              style: const TextStyle(fontSize: 18),
                              decoration: const InputDecoration(
                                labelText: 'ID & Police Clearance Status',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: WeCareColors.amberSoftBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: WeCareColors.amberBorder,
                                ),
                              ),
                              child: const Text(
                                'New volunteers enter "Pending RWA Approval" until Ward 12 RWA Admin verifies and approves their badge.',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          ElevatedButton.icon(
                            onPressed: () async {
                              if (isVolunteer && _isCreateMode) {
                                await widget.repository.registerVolunteerWithKyc(
                                  name: _nameCtrl.text,
                                  addressLabel: _addressCtrl.text,
                                  verificationSummary: _kycSummaryCtrl.text,
                                );
                              } else {
                                await widget.repository.signInRole(
                                  role: _selectedRole,
                                  email: _emailOrPhoneCtrl.text,
                                  password: _passwordCtrl.text,
                                );
                              }
                            },
                            icon: Icon(
                              _isCreateMode
                                  ? Icons.person_add_rounded
                                  : Icons.login_rounded,
                            ),
                            label: Text(
                              isVolunteer && _isCreateMode
                                  ? 'Submit Volunteer KYC for RWA Approval'
                                  : _isCreateMode
                                      ? 'Create Account & Continue'
                                      : 'Sign In & Open Portal',
                            ),
                          ),
                          if (!isAdmin) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => widget.repository.signInRole(
                                role: _selectedRole,
                              ),
                              icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                              label: const Text('Continue with Google (Demo)'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
