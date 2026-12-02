import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_form_field.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_validators.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthLoginRequested(_email.text.trim(), _password.text),
    );
  }

  void _reset() {
    final error = AuthValidators.email(_email.text);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    context.read<AuthBloc>().add(
      AuthPasswordResetRequested(_email.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthBloc>().state is AuthLoading;
    return AuthScaffold(
      title: 'Ingresa a tu billetera',
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              AuthFormField(
                controller: _email,
                label: 'Correo',
                validator: AuthValidators.email,
              ),
              AuthFormField(
                controller: _password,
                label: 'Contraseña',
                obscure: true,
                validator: AuthValidators.password,
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: loading ? null : _submit,
          child: loading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Ingresar'),
        ),
        TextButton(
          onPressed: loading ? null : _reset,
          child: const Text('¿Olvidaste tu contraseña?'),
        ),
        TextButton(
          onPressed: loading
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
                ),
          child: const Text('Crear cuenta'),
        ),
      ],
    );
  }
}
