import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class YandexLoginScreen extends StatefulWidget {
  const YandexLoginScreen({super.key});

  @override
  State<YandexLoginScreen> createState() => _YandexLoginScreenState();
}

class _YandexLoginScreenState extends State<YandexLoginScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.contains('access_token=')) {
              final uri = Uri.parse(request.url);
              final token = uri.fragment.contains('access_token=')
                  ? Uri.parse('?${uri.fragment}').queryParameters['access_token']
                  : uri.queryParameters['access_token'];
              if (token != null && token.isNotEmpty) {
                Navigator.pop(context, token);
              }
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(
        'https://oauth.yandex.ru/authorize?response_type=token&client_id=23cabbbdc6cd418abb4b39c32c41195d',
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход в Яндекс Музыку')),
      body: WebViewWidget(controller: _controller),
    );
  }
}
