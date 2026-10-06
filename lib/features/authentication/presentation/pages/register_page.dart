import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/register_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms to continue.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your account details are valid.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 850;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 22,
                vertical: isWide ? 36 : 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RegisterBrand(),
        const SizedBox(height: 34),
        const RegisterIntro(isCompact: true),
        const SizedBox(height: 26),
        _buildFormCard(),
        const SizedBox(height: 22),
        RegisterSignInLink(onPressed: () => context.go('/login')),
      ],
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 9,
          child: Padding(
            padding: const EdgeInsets.only(right: 52),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RegisterBrand(),
                const SizedBox(height: 66),
                const RegisterIntro(isCompact: false),
                const SizedBox(height: 40),
                const RegisterAudienceArtwork(),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFormCard(),
              const SizedBox(height: 22),
              RegisterSignInLink(onPressed: () => context.go('/login')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return RegisterFormCard(
      formKey: _formKey,
      nameController: _nameController,
      emailController: _emailController,
      passwordController: _passwordController,
      confirmPasswordController: _confirmPasswordController,
      obscurePassword: _obscurePassword,
      obscureConfirmation: _obscureConfirmation,
      acceptedTerms: _acceptedTerms,
      onTogglePassword: () => setState(() {
        _obscurePassword = !_obscurePassword;
      }),
      onToggleConfirmation: () => setState(() {
        _obscureConfirmation = !_obscureConfirmation;
      }),
      onTermsChanged: (value) => setState(() {
        _acceptedTerms = value ?? false;
      }),
      onSubmit: _submit,
      validateName: _validateName,
      validateEmail: _validateEmail,
      validatePassword: _validatePassword,
      validateConfirmation: _validateConfirmation,
    );
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().length < 2) return 'Enter at least 2 characters.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 8) return 'Use at least 8 characters.';
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }
}
