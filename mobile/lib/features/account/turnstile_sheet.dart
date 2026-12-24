import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/api_url.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/sheet_footer.dart';
import 'package:webview_flutter/webview_flutter.dart';

final _page = apiUrl.resolve('/turnstile');

// The widget of Cloudflare is 65 high.
const _pageHeight = 96.0;

// Shows the Turnstile page of the API, as Turnstile runs only in a web page. Returns its token, or null when the user closes the sheet. A token works once, so every request opens it again.
Future<String?> showTurnstileSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TurnstileSheet(),
    );

class _TurnstileSheet extends StatefulWidget {
  const _TurnstileSheet();

  @override
  State<_TurnstileSheet> createState() => _TurnstileSheetState();
}

class _TurnstileSheetState extends State<_TurnstileSheet> {
  var _hasFailed = false;

  late final _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..addJavaScriptChannel('TurnstileChannel', onMessageReceived: _receive)
    ..setNavigationDelegate(
      NavigationDelegate(
        // The channel is open to every page in this view, so no link may lead to another one.
        onNavigationRequest: (request) => request.isMainFrame
            ? NavigationDecision.prevent
            : NavigationDecision.navigate,
        // Cloudflare tries addresses that may fail, so only the page itself counts.
        onHttpError: (error) {
          if (error.request?.uri == _page) _fail();
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) _fail();
        },
      ),
    )
    ..loadRequest(_page);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.setBackgroundColor(context.colors.surface);
  }

  void _fail() {
    if (mounted) setState(() => _hasFailed = true);
  }

  void _receive(JavaScriptMessage message) {
    if (jsonDecode(message.message) case {'token': final String token}) {
      // A sheet that is already closing would close the page below.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.pop(context, token);
      }
    } else {
      _fail();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: sidePadding),
          child: Column(
            spacing: space8,
            children: [
              Semantics(
                header: true,
                child: const Text('Security check', style: headingStyle),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  _hasFailed
                      ? 'Could not load the check. Check your internet, then close this and try again.'
                      : 'This keeps bots out. It closes on its own.',
                  textAlign: TextAlign.center,
                  style: rowStyle.copyWith(color: context.colors.muted),
                ),
              ),
              SizedBox(
                height: _pageHeight,
                child: _hasFailed
                    ? null
                    : WebViewWidget(controller: _controller),
              ),
            ],
          ),
        ),
      ),
      const SheetFooter(),
    ],
  );
}
