import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../widgets/language_switch_button.dart';
import 'admin_dashboard_screen.dart';

/// Screen 12: Admin Login using Firebase Email/Password + `admins` collection check.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _checkingSession = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkExistingAdminSession();
  }

  Future<void> _checkExistingAdminSession() async {
    if (!widget.firebaseReady) {
      setState(() => _checkingSession = false);
      return;
    }

    final auth = AuthService(firebaseReady: widget.firebaseReady);
    final user = auth.currentUser;
    if (user != null) {
      final isAdmin = await auth.isUserAdmin(user.uid);
      if (isAdmin && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => AdminDashboardScreen(
              firebaseReady: widget.firebaseReady,
            ),
          ),
        );
        return;
      }
    }
    if (mounted) setState(() => _checkingSession = false);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final auth = AuthService(firebaseReady: widget.firebaseReady);
      final allowed = await auth.signInAdmin(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      if (!allowed) {
        setState(() => _errorMessage = l10n.notAuthorizedAdmin);
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AdminDashboardScreen(
            firebaseReady: widget.firebaseReady,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message ?? e.code);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminLogin),
        actions: const [LanguageSwitchButton()],
      ),
      body: _checkingSession
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (!widget.firebaseReady)
                  Card(
                    color: AppColors.softTint,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.secondaryMaroon,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.firebaseNotConnectedAdmin,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.softTint,
                            child: Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 32,
                              color: AppColors.secondaryMaroon,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.adminAccess,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.secondaryMaroon),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.signInSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            enabled: widget.firebaseReady && !_submitting,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.requiredField
                                : null,
                            decoration: InputDecoration(
                              labelText: l10n.emailAddress,
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            enabled: widget.firebaseReady && !_submitting,
                            validator: (v) => (v == null || v.isEmpty)
                                ? l10n.requiredField
                                : null,
                            decoration: InputDecoration(
                              labelText: l10n.password,
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: (!widget.firebaseReady || _submitting)
                                ? null
                                : _login,
                            icon: _submitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.login_rounded),
                            label: Text(l10n.signIn),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
