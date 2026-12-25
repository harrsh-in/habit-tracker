import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/api_url.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/features/account/account_link.dart';
import 'package:nudge/features/account/request_error.dart';
import 'package:webview_flutter/webview_flutter.dart';

// The height of the widget of Turnstile.
const _height = 65.0;

// The security check, as the Turnstile page of the API, because Turnstile runs only in a web page. It gives one token. A new box makes a new check.
class TurnstileBox extends StatefulWidget {
  const TurnstileBox({required this.onToken, super.key});

  final ValueChanged<String> onToken;

  @override
  State<TurnstileBox> createState() => _TurnstileBoxState();
}

class _TurnstileBoxState extends State<TurnstileBox> {
  var _hasFailed = false;
  Uri? _page;
  // Fails the check when nothing loads.
  Timer? _loadTimer;

  late final _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    // The text of the box shows through until the widget covers it.
    ..setBackgroundColor(Colors.transparent)
    ..addJavaScriptChannel('TurnstileChannel', onMessageReceived: _receive)
    ..setNavigationDelegate(
      NavigationDelegate(
        // The channel is open to every page in this view, so no link may lead to another one.
        onNavigationRequest: (request) => request.isMainFrame
            ? NavigationDecision.prevent
            : NavigationDecision.navigate,
        // Cloudflare tries addresses that may fail, so only the page itself counts.
        onHttpError: (error) {
          if (error.request?.uri == _page) _fail('http_error');
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) _fail('page_error');
        },
      ),
    );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = apiUrl.resolve(
      '/turnstile?theme=${Theme.of(context).brightness.name}',
    );
    // A change of theme comes here for each step of its animation.
    if (page != _page) _load(page);
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  void _load(Uri page) {
    _page = page;
    _controller.loadRequest(page);
    _loadTimer?.cancel();
    _loadTimer = Timer(requestTimeout, () => _fail('timeout'));
  }

  void _fail(String reason) {
    if (!mounted || _hasFailed) return;
    logLine('Security check failed', {'reason': reason}, isProblem: true);
    setState(() => _hasFailed = true);
  }

  void _receive(JavaScriptMessage message) {
    if (!mounted) return;
    switch (jsonDecode(message.message)) {
      case {'token': final String token}:
        widget.onToken(token);
      case {'isReady': true}:
        _loadTimer?.cancel();
      default:
        _fail('check_error');
    }
  }

  void _tryAgain() {
    setState(() => _hasFailed = false);
    if (_page case final page?) _load(page);
  }

  @override
  Widget build(BuildContext context) => _hasFailed
      ? Column(
          children: [
            const RequestError(
              'Could not load the security check. Check your internet and try again.',
            ),
            AccountLink(
              'Try again',
              alignment: Alignment.center,
              onTap: _tryAgain,
            ),
          ],
        )
      : Container(
          height: _height,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: corners,
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  'Security check ...',
                  style: rowStyle.copyWith(color: context.colors.muted),
                ),
              ),
              WebViewWidget(controller: _controller),
            ],
          ),
        );
}
