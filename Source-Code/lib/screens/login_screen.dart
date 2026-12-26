import 'package:flutter/material.dart';

import '../state/safora_controller.dart';
import '../widgets/safora_card.dart';
import '../widgets/safora_logo.dart';

/// Professional authentication screen supporting Email/Password Sign In
/// and new User Registration with role-based access control.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.controller,
  });

  final SaforaController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _departmentController =
      TextEditingController(text: 'Field Operations');
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _departmentController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = _isRegisterMode
        ? widget.controller.register(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            department: _departmentController.text,
          )
        : widget.controller.login(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!result.success) {
      setState(() => _errorMessage = result.error ?? 'Authentication failed.');
    }
  }

  void _fillAndLogin(String email, String password) {
    setState(() {
      _isRegisterMode = false;
      _errorMessage = null;
      _emailController.text = email;
      _passwordController.text = password;
    });
    final result = widget.controller.login(email: email, password: password);
    if (!result.success) {
      setState(() => _errorMessage = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Center(child: SaforaLogo(size: 76)),
                  const SizedBox(height: 14),
                  Text(
                    'Safora Safety Management',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isRegisterMode
                        ? 'Create a secure account to track safety & projects'
                        : 'Sign in with your email and password to continue',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SaforaCard(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SegmentedButton<bool>(
                            segments: const <ButtonSegment<bool>>[
                              ButtonSegment<bool>(
                                value: false,
                                label: Text('Sign In'),
                                icon: Icon(Icons.login_rounded),
                              ),
                              ButtonSegment<bool>(
                                value: true,
                                label: Text('Register'),
                                icon: Icon(Icons.person_add_outlined),
                              ),
                            ],
                            selected: <bool>{_isRegisterMode},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _isRegisterMode = selection.first;
                                _errorMessage = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          if (_isRegisterMode) ...<Widget>[
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (val) {
                                if (_isRegisterMode &&
                                    (val == null || val.trim().length < 2)) {
                                  return 'Enter at least 2 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _departmentController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Department / Team',
                                prefixIcon: Icon(Icons.groups_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'name@safora.app',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (val) {
                              final v = val?.trim() ?? '';
                              if (v.isEmpty || !v.contains('@')) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  );
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.length < 6) {
                                return 'Minimum 6 characters required';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          if (_errorMessage != null) ...<Widget>[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _errorMessage!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _submit,
                            icon: Icon(
                              _isRegisterMode
                                  ? Icons.how_to_reg_rounded
                                  : Icons.lock_open_rounded,
                            ),
                            label: Text(
                              _isRegisterMode ? 'Create Account' : 'Sign In',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SaforaCard(
                    padding: const EdgeInsets.all(14),
                    color: colorScheme.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Quick Demo Access (Salted SHA-256 Auth)',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _fillAndLogin('admin@safora.app', 'Admin@123'),
                              icon: const Icon(Icons.admin_panel_settings_outlined),
                              label: const Text('Demo Admin'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _fillAndLogin('user@safora.app', 'User@123'),
                              icon: const Icon(Icons.person_outline),
                              label: const Text('Demo User'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
