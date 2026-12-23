import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------------------------------------------------------------------------
// Module B — feedback / support email tile (url_launcher)
//
// Dependencies (pubspec.yaml), current Flutter 3.47+:
//   material_ui: ^1.14.0
//   url_launcher: ^6.3.3
//
// Older Flutter (< 3.47): omit material_ui and change the first import in this
// file to package:flutter/material.dart.
//
// Drop this file into your project (for example: lib/support/feedback_email_tile.dart).
// Tapping the tile tries to open the user's email app with a pre-filled message.
// If no email app is available (or launch fails), the recipient, subject, and
// body are copied to the clipboard and a SnackBar explains what happened.
//
// Platform configuration required by url_launcher (also see README.md):
//   Android: add a <queries> block for mailto in AndroidManifest.xml.
//   iOS:     add <string>mailto</string> under LSApplicationQueriesSchemes in
//            Info.plist.
// Note: this widget calls launchUrl() directly and handles failure, following
// the url_launcher guidance. The platform entries are still recommended /
// needed if your app uses canLaunchUrl() elsewhere, and for consistent mailto
// visibility on Android 11+.
// ---------------------------------------------------------------------------

const Color _paper = Color(0xFFFFFDF8);
const Color _maroon = Color(0xFF431A11);
const Color _maroonSoft = Color(0xFF68564B);
const Color _saffron = Color(0xFFD96B14);
const Color _saffronInk = Color(0xFF8A3404);
const Color _saffronSoft = Color(0xFFFFF0DC);
const Color _line = Color(0xFFEADBC6);

/// Encodes query parameters for non-http(s) schemes such as `mailto:`.
///
/// Using [Uri]'s `queryParameters` with a `mailto:` URI can turn spaces into
/// `+` on some platforms, which email apps display literally. Encoding values
/// with [Uri.encodeComponent] keeps spaces as `%20`.
String _encodeQueryParameters(Map<String, String> params) {
  return params.entries
      .map(
        (MapEntry<String, String> entry) =>
            '${Uri.encodeComponent(entry.key)}='
            '${Uri.encodeComponent(entry.value)}',
      )
      .join('&');
}

/// A tappable card that opens the user's email app with a pre-filled email.
///
/// ```dart
/// FeedbackEmailTile(
///   email: 'support@example.com',
///   subject: 'Content Error - Seekho Sanatan',
///   body: 'Namaste,\n\nPage/section: \nWhat I found: \n'
///       'Suggested correction: \nSource (if known): \n',
///   title: 'Report a content error',
///   subtitle: 'Opens your email app with a ready-to-fill template',
///   icon: Icons.edit_note_rounded,
/// )
/// ```
///
/// If the email app cannot be opened, the full message details are copied to
/// the clipboard and the user is told what happened, so they are never stuck
/// on a dead button.
class FeedbackEmailTile extends StatefulWidget {
  const FeedbackEmailTile({
    super.key,
    required this.email,
    required this.subject,
    this.body = '',
    this.title = 'Email support',
    this.subtitle = 'Opens your email app with a pre-filled message',
    this.icon = Icons.email_outlined,
    this.margin = EdgeInsets.zero,
    this.enabled = true,
  });

  /// Recipient address, for example `support@example.com`.
  final String email;

  /// Pre-filled email subject.
  final String subject;

  /// Pre-filled email body. Use `\n` for line breaks. May be empty.
  final String body;

  /// Card heading.
  final String title;

  /// Short helper text shown under [title].
  final String subtitle;

  /// Leading icon.
  final IconData icon;

  /// Outer margin of the card. Defaults to zero.
  final EdgeInsetsGeometry margin;

  /// Set to false to disable the tile (for example while another onboarding
  /// step is incomplete).
  final bool enabled;

  @override
  State<FeedbackEmailTile> createState() => _FeedbackEmailTileState();
}

class _FeedbackEmailTileState extends State<FeedbackEmailTile> {
  bool _isLaunching = false;

  Uri _buildMailtoUri() {
    final Map<String, String> query = <String, String>{
      'subject': widget.subject,
      if (widget.body.trim().isNotEmpty) 'body': widget.body,
    };
    return Uri(
      scheme: 'mailto',
      path: widget.email.trim(),
      query: query.isEmpty ? null : _encodeQueryParameters(query),
    );
  }

  String _plainTextFallback() {
    final StringBuffer buffer = StringBuffer()
      ..writeln('To: ${widget.email.trim()}');
    if (widget.subject.trim().isNotEmpty) {
      buffer.writeln('Subject: ${widget.subject}');
    }
    if (widget.body.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..write(widget.body);
    }
    return buffer.toString().trimRight();
  }

  Future<void> _launchEmail() async {
    if (_isLaunching || !widget.enabled) return;

    setState(() => _isLaunching = true);

    bool launched = false;
    try {
      // Call launchUrl() directly and handle failure rather than relying on
      // canLaunchUrl(), which can return false even when launchUrl() works.
      launched = await launchUrl(_buildMailtoUri());
    } catch (_) {
      // Missing plugin, platform exception, or no handler: fall back below.
      launched = false;
    }

    if (!mounted) return;

    if (!launched) {
      await _copyToClipboardAndExplain();
    }

    if (mounted) {
      setState(() => _isLaunching = false);
    }
  }

  Future<void> _copyToClipboardAndExplain() async {
    bool copied = false;
    try {
      await Clipboard.setData(ClipboardData(text: _plainTextFallback()));
      copied = true;
    } catch (_) {
      copied = false;
    }

    if (!mounted) return;

    final String message = copied
        ? 'No email app found. Email details copied — paste them into your '
              'email app.'
        : 'Could not open your email app. Please write to ${widget.email} '
              'from your email app.';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool interactive = widget.enabled && !_isLaunching;

    return Card(
      margin: widget.margin,
      elevation: 0,
      color: _paper,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _line),
      ),
      child: ListTile(
        enabled: interactive,
        onTap: interactive ? _launchEmail : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _saffronSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(widget.icon, color: _saffronInk, size: 23),
        ),
        title: Text(
          widget.title,
          style: text.titleMedium?.copyWith(
            color: _maroon,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            widget.subtitle,
            style: text.bodySmall?.copyWith(color: _maroonSoft, height: 1.45),
          ),
        ),
        trailing: _isLaunching
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(_saffron),
                ),
              )
            : const Icon(Icons.send_rounded, color: _saffronInk, size: 20),
      ),
    );
  }
}
