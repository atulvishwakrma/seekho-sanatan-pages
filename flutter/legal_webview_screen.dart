import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ---------------------------------------------------------------------------
// Module A — hosted legal pages inside the app (webview_flutter)
//
// Dependencies (pubspec.yaml), current Flutter 3.47+:
//   material_ui: ^1.14.0
//   webview_flutter: ^4.14.1
//
// Older Flutter (< 3.47): omit material_ui and change the import in this file
// and about_legal_screen.dart to package:flutter/material.dart.
//
// Drop this file into your project (for example: lib/legal/legal_webview_screen.dart).
// It loads a single hosted legal page, shows a loading state, offers an offline
// retry screen, and keeps http/https links inside the WebView. mailto: links
// are copied to the clipboard because a WebView cannot open the email app.
// ---------------------------------------------------------------------------

const Color _kCream = Color(0xFFFFF8EC);
const Color _kMaroon = Color(0xFF431A11);
const Color _kMaroonSoft = Color(0xFF68564B);
const Color _kSaffron = Color(0xFFD96B14);
const Color _kSaffronSoft = Color(0xFFFFF0DC);

/// Displays one hosted legal / information page from GitHub Pages inside the
/// app, with a loading indicator and an offline fallback with retry.
///
/// Example:
/// ```dart
/// Navigator.of(context).push(
///   MaterialPageRoute<void>(
///     builder: (_) => LegalWebViewScreen(
///       title: 'Privacy Policy',
///       url: Uri.parse('https://username.github.io/repo/privacy.html'),
///     ),
///   ),
/// );
/// ```
class LegalWebViewScreen extends StatefulWidget {
  const LegalWebViewScreen({super.key, required this.title, required this.url});

  /// Title shown in the app bar, for example "Privacy Policy".
  final String title;

  /// Full `http` or `https` URL of the hosted legal page.
  final Uri url;

  @override
  State<LegalWebViewScreen> createState() => _LegalWebViewScreenState();
}

class _LegalWebViewScreenState extends State<LegalWebViewScreen> {
  late final WebViewController _controller;

  bool _isLoading = true;
  bool _hasError = false;
  int _progress = 0;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      // The pages are static HTML/CSS. Disabling JavaScript reduces attack
      // surface and is enough for everything on these pages.
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setBackgroundColor(_kCream)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _handleNavigationRequest,
          onProgress: (int progress) {
            if (!mounted) return;
            final int next = progress < 0
                ? 0
                : (progress > 100 ? 100 : progress);
            if (next != _progress) {
              setState(() => _progress = next);
            }
          },
          onPageStarted: (String url) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (String url) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
              _progress = 100;
            });
          },
          onWebResourceError: (WebResourceError error) {
            // Sub-resource failures (for example a missing icon) should not
            // replace a page that otherwise loaded fine.
            if (error.isForMainFrame == false) return;
            if (!mounted) return;
            setState(() {
              _hasError = true;
              _isLoading = false;
            });
          },
        ),
      );

    unawaited(_controller.loadRequest(widget.url));
  }

  @override
  void didUpdateWidget(covariant LegalWebViewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _load(widget.url);
    }
  }

  void _load(Uri url) {
    if (mounted) {
      setState(() {
        _hasError = false;
        _isLoading = true;
        _progress = 0;
      });
    }
    unawaited(_controller.loadRequest(url));
  }

  void _retry() => _load(widget.url);

  Future<NavigationDecision> _handleNavigationRequest(
    NavigationRequest request,
  ) async {
    final Uri? uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;

    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return NavigationDecision.navigate;
    }

    if (uri.scheme == 'mailto') {
      // A WebView cannot hand mailto: to the email app. Copy the address so
      // the user can paste it into their email app instead of hitting a dead
      // end. If you also use Module B (FeedbackEmailTile), use that tile for
      // the primary support action.
      final String address = uri.path;
      final bool hasAddress = address.isNotEmpty;
      final String copiedText = hasAddress ? address : request.url;
      bool copied = false;
      try {
        await Clipboard.setData(ClipboardData(text: copiedText));
        copied = true;
      } catch (_) {
        copied = false;
      }
      if (!mounted) return NavigationDecision.prevent;
      if (copied) {
        final String label = hasAddress ? address : 'The email link';
        _showSnack('$label copied. Paste it into your email app.');
      } else if (hasAddress) {
        _showSnack('Email address: $address');
      } else {
        _showSnack('Email links cannot be opened inside the app.');
      }
      return NavigationDecision.prevent;
    }

    _showSnack('This link type is not supported inside the app.');
    return NavigationDecision.prevent;
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      // Handle Android system back (and predictive back) manually: go back
      // inside the WebView first, otherwise leave the screen.
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final NavigatorState navigator = Navigator.of(context);
        if (await _controller.canGoBack()) {
          if (!mounted) return;
          await _controller.goBack();
          return;
        }
        if (mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: _kCream,
        appBar: AppBar(
          backgroundColor: _kMaroon,
          foregroundColor: _kCream,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: <Widget>[
            IconButton(
              tooltip: 'Reload page',
              onPressed: _hasError
                  ? _retry
                  : () => unawaited(_controller.reload()),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            WebViewWidget(controller: _controller),
            if (_isLoading && !_hasError)
              Positioned.fill(child: _LoadingOverlay(progress: _progress)),
            if (_hasError)
              Positioned.fill(child: _OfflineFallback(onRetry: _retry)),
          ],
        ),
      ),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay({required this.progress});

  final int progress;

  @override
  Widget build(BuildContext context) {
    final bool showProgress = progress > 0 && progress < 100;
    return ColoredBox(
      color: _kCream,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 168,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: showProgress ? progress / 100 : null,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFFFE4C3),
                    valueColor: const AlwaysStoppedAnimation<Color>(_kSaffron),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                showProgress ? 'Loading… $progress%' : 'Loading…',
                style: const TextStyle(
                  color: _kMaroonSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineFallback extends StatelessWidget {
  const _OfflineFallback({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return ColoredBox(
      color: _kCream,
      child: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: _kSaffronSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.wifi_off_rounded,
                      size: 36,
                      color: _kMaroon,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Couldn’t load this page',
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(
                      color: _kMaroon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Please check your internet connection and try again. '
                    'These legal pages are hosted online, so they need a '
                    'connection to open.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: _kMaroonSoft,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try again'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _kSaffron,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(170, 48),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'If you are already online, the page may be temporarily '
                    'unavailable. Please try again in a little while.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: _kMaroonSoft,
                      height: 1.45,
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
