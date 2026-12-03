import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/bloc/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_form_field.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:wallet_unsaac/features/auth/presentation/widgets/auth_validators.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthRegisterRequested(_email.text.trim(), _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => AuthScaffold(
        title: 'Crea tu cuenta',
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
                AuthFormField(
                  controller: _confirm,
                  label: 'Confirmar contraseña',
                  obscure: true,
                  validator: (v) =>
                      AuthValidators.confirmation(v, _password.text),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: state is AuthLoading ? null : _submit,
            child: const Text('Registrarme'),
          ),
          TextButton(
            onPressed: () => context.canPop()
                ? context.pop()
                : context.goNamed(AppRoutes.loginName),
            child: const Text('Ya tengo cuenta'),
          ),
        ],
      ),
    );
  }
}
