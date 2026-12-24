import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

// Stands in for the web view that shows the security check.
class FakeWebView extends WebViewPlatform {
  // What the page sends once it is loaded. Null waits for [send].
  String? answer = '{"token":"passed"}';
  final opened = <Uri>[];
  late void Function(String message) send;
  late NavigationRequestCallback onNavigationRequest;
  late HttpResponseErrorCallback onHttpError;
  late WebResourceErrorCallback onWebResourceError;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _Controller(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _NavigationDelegate(params, this);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _View(params);
}

class _Controller extends PlatformWebViewController {
  _Controller(super.params, this._view) : super.implementation();

  final FakeWebView _view;
  late void Function(String message) _send;

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    _view.opened.add(params.uri);
    // After the frame that shows it, as a real page answers later too.
    await Future<void>.delayed(Duration.zero);
    if (_view.answer case final answer?) _send(answer);
  }

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    // The name the page of the API uses.
    expect(params.name, 'TurnstileChannel');
    _view.send = _send = (message) =>
        params.onMessageReceived(JavaScriptMessage(message: message));
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}
}

class _NavigationDelegate extends PlatformNavigationDelegate {
  _NavigationDelegate(super.params, this._view) : super.implementation();

  final FakeWebView _view;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async => _view.onNavigationRequest = onNavigationRequest;

  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback onHttpError) async =>
      _view.onHttpError = onHttpError;

  @override
  Future<void> setOnWebResourceError(
    WebResourceErrorCallback onWebResourceError,
  ) async => _view.onWebResourceError = onWebResourceError;
}

class _View extends PlatformWebViewWidget {
  _View(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
