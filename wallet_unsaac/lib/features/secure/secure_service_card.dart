import 'package:flutter/material.dart';
import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';
import 'package:wallet_unsaac/core/widgets/service_card.dart';

/// Comprueba un servicio que exige credencial. La clave llega por
/// --dart-define=SERVICE_TOKEN y nunca se muestra ni se guarda.
class SecureServiceCard extends StatefulWidget {
  const SecureServiceCard({
    super.key,
    this.client,
    this.url = ApiConfig.serviceUrl,
    this.token = ApiConfig.serviceToken,
  });

  final ApiClient? client;
  final String url;
  final String token;

  @override
  State<SecureServiceCard> createState() => _SecureServiceCardState();
}

class _SecureServiceCardState extends State<SecureServiceCard> {
  late final ApiClient _client = widget.client ?? ApiClient();
  bool _loading = false;
  bool _accepted = false;
  String? _error;

  Future<void> _check() async {
    setState(() {
      _loading = true;
      _accepted = false;
      _error = null;
    });
    String? error;
    try {
      await _client.getJson(Uri.parse(widget.url), token: widget.token);
    } on ApiException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      _accepted = error == null;
    });
  }

  @override
  Widget build(BuildContext context) => ServiceCard(
    icon: Icons.key_outlined,
    title: 'Servicio con credencial',
    child: _loading
        ? const ServiceLoading('Comprobando…')
        : _error != null
        ? ServiceError(message: _error!, onRetry: _check)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _accepted
                    ? 'El servicio aceptó la credencial.'
                    : widget.token.isEmpty
                    ? 'No se compiló con ninguna credencial.'
                    : 'Hay una credencial configurada.',
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: _check,
                child: const Text('Comprobar'),
              ),
            ],
          ),
  );
}
