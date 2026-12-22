import 'package:flutter/material.dart';

import '../../../shared/ui/colors.dart';
import '../models/login_credentials.dart';
import '../services/auth_service.dart';
import '../viewmodels/login_viewmodel.dart';
import 'login_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.onSuccess,
    AuthService? auth,
    LoginViewModel? viewModel,
  }) : _auth = auth,
       _viewModel = viewModel;

  final VoidCallback onSuccess;
  final AuthService? _auth;
  final LoginViewModel? _viewModel;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  late final LoginViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget._viewModel == null;
    _viewModel =
        widget._viewModel ?? LoginViewModel(authGateway: widget._auth);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _showSnackbar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _logIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ok = await _viewModel.logIn(
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;

    if (ok) {
      widget.onSuccess();
    } else if (_viewModel.errorMessage != null) {
      _showSnackbar(_viewModel.errorMessage!);
    }
  }

  Future<void> _recoverPassword() async {
    final errorMessage = await _viewModel.recoverPassword(_emailCtrl.text);
    if (!mounted) return;

    _showSnackbar(
      errorMessage ?? 'Te enviamos un correo para restablecer tu contraseña',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final isLoading = _viewModel.isLoading;
        final hidePassword = _viewModel.hidePassword;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LoginField(
                label: 'Correo electrónico',
                controller: _emailCtrl,
                icon: Icons.mail_outline,
                hint: 'ejemplo@templo.com',
                keyboard: TextInputType.emailAddress,
                action: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: LoginCredentials.validateEmail,
              ),
              const SizedBox(height: 16),
              LoginField(
                label: 'Contraseña',
                controller: _passCtrl,
                icon: Icons.lock_outline,
                hideText: hidePassword,
                action: TextInputAction.done,
                onSubmitted: (_) => _logIn(),
                autofillHints: const [AutofillHints.password],
                validator: LoginCredentials.validatePassword,
                suffix: IconButton(
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF6B6B6B),
                    size: 20,
                  ),
                  onPressed: _viewModel.togglePasswordVisibility,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: isLoading ? null : _recoverPassword,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1A1A1A),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _logIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kRojo,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'INICIAR SESIÓN',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
