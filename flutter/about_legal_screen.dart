import 'package:material_ui/material_ui.dart';

import 'legal_webview_screen.dart';

// ---------------------------------------------------------------------------
// Module A (hosted legal pages) â€” About & Legal hub screen
//
// Dependencies (pubspec.yaml), current Flutter 3.47+:
//   material_ui: ^1.14.0
//   webview_flutter: ^4.14.1
//
// Older Flutter (< 3.47): omit material_ui and change the first import in
// this file and legal_webview_screen.dart to package:flutter/material.dart.
//
// Drop this file next to legal_webview_screen.dart
// (for example: lib/legal/about_legal_screen.dart).
//
// BEFORE PUBLISHING, edit LegalPagesConfig.baseUrl below to match your GitHub
// Pages URL. Use the base URL only, with no trailing slash and no file name.
// Example:
//   https://your-username.github.io/seekho-sanatan-pages
// ---------------------------------------------------------------------------

const Color _cream = Color(0xFFFFF8EC);
const Color _paper = Color(0xFFFFFDF8);
const Color _maroon = Color(0xFF431A11);
const Color _maroonSoft = Color(0xFF68564B);
const Color _saffronInk = Color(0xFF8A3404);
const Color _saffronSoft = Color(0xFFFFF0DC);
const Color _line = Color(0xFFEADBC6);

/// Central configuration for the six hosted legal / information pages.
class LegalPagesConfig {
  const LegalPagesConfig._();

  /// TODO: Replace this with your GitHub Pages base URL.
  ///
  /// Format: `https://<username>.github.io/<repository>`
  /// No trailing slash, no `index.html`, no placeholder text.
  static const String baseUrl =
      'https://atulvishwakrma.github.io/seekho-sanatan-pages';

  static const String privacyPath = 'privacy.html';
  static const String termsPath = 'terms.html';
  static const String disclaimerPath = 'disclaimer.html';
  static const String copyrightPath = 'copyright.html';
  static const String aboutPath = 'about.html';
  static const String contactPath = 'contact.html';

  /// The pages listed in [AboutLegalScreen], in display order.
  static const List<LegalDocument> documents = <LegalDocument>[
    LegalDocument(
      title: 'Privacy Policy',
      subtitle: 'What we collect and donâ€™t collect, local data, and your DPDP rights.',
      path: privacyPath,
      icon: Icons.privacy_tip_outlined,
    ),
    LegalDocument(
      title: 'Terms & Conditions',
      subtitle: 'The ground rules for using Seekho Sanatan.',
      path: termsPath,
      icon: Icons.description_outlined,
    ),
    LegalDocument(
      title: 'Religious & Spiritual Content Disclaimer',
      subtitle:
          'How to read our content, and its limits as a learning resource.',
      path: disclaimerPath,
      icon: Icons.menu_book_outlined,
    ),
    LegalDocument(
      title: 'Copyright & IP Policy',
      subtitle: 'Public-domain scriptures and the Appâ€™s original work.',
      path: copyrightPath,
      icon: Icons.copyright_rounded,
    ),
    LegalDocument(
      title: 'About Seekho Sanatan',
      subtitle: 'Why the App exists, what it offers, and who develops it.',
      path: aboutPath,
      icon: Icons.info_outline_rounded,
    ),
    LegalDocument(
      title: 'Contact & Support',
      subtitle: 'Report a content error, get help, or contact the developer.',
      path: contactPath,
      icon: Icons.mail_outline_rounded,
    ),
  ];
}

/// Metadata for one hosted legal / information page.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.icon,
  });

  /// App bar title and list title for the page.
  final String title;

  /// One-line description shown under [title].
  final String subtitle;

  /// File name relative to the GitHub Pages base URL, e.g. `privacy.html`.
  final String path;

  /// Leading icon shown in the list.
  final IconData icon;
}

/// An "About & Legal" screen that lists the hosted documents and opens each
/// one inside the app using [LegalWebViewScreen].
///
/// Use it from a settings menu, an About tile, or the app's profile screen:
/// ```dart
/// Navigator.of(context).push(
///   MaterialPageRoute<void>(builder: (_) => const AboutLegalScreen()),
/// );
/// ```
class AboutLegalScreen extends StatelessWidget {
  const AboutLegalScreen({
    super.key,
    this.baseUrl = LegalPagesConfig.baseUrl,
    this.documents = LegalPagesConfig.documents,
  });

  /// Base URL of the GitHub Pages site. Defaults to [LegalPagesConfig.baseUrl].
  final String baseUrl;

  /// Documents to show. Defaults to [LegalPagesConfig.documents].
  final List<LegalDocument> documents;

  bool get _isPlaceholder =>
      baseUrl.trim().isEmpty || baseUrl.contains('YOUR_');

  Future<void> _openDocument(
    BuildContext context,
    LegalDocument document,
  ) async {
    if (_isPlaceholder) {
      _showMessage(
        context,
        'Legal pages are not configured yet. Set LegalPagesConfig.baseUrl '
        'in about_legal_screen.dart.',
      );
      return;
    }

    final String normalizedBase = baseUrl.trim().replaceFirst(
      RegExp(r'/+$'),
      '',
    );
    final Uri? uri = Uri.tryParse('$normalizedBase/${document.path}');
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      _showMessage(
        context,
        'The legal pages URL is invalid. Check LegalPagesConfig.baseUrl.',
      );
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LegalWebViewScreen(title: document.title, url: uri),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _maroon,
        foregroundColor: _cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('About & Legal'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: <Widget>[
            _HeaderCard(text: text),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
              child: Text(
                'LEGAL & INFORMATION',
                style: text.labelMedium?.copyWith(
                  color: _maroonSoft,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: _paper,
              surfaceTintColor: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: _line),
              ),
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < documents.length; i++) ...<Widget>[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        indent: 76,
                        endIndent: 16,
                        color: _line,
                      ),
                    _LegalDocumentTile(
                      document: documents[i],
                      onTap: () async {
                        await _openDocument(context, documents[i]);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _saffronSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0D2AD)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.info_outline_rounded,
                    color: _saffronInk,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'These pages are hosted on GitHub Pages and open inside '
                      'the app. An internet connection is required. If a page '
                      'does not load, check your connection and tap Try again.',
                      style: text.bodySmall?.copyWith(
                        color: _maroonSoft,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.text});

  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF4E190E),
            Color(0xFF742813),
            Color(0xFFA2470C),
          ],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1F431A11),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1FFFFFFF),
              border: Border.all(color: const Color(0x66FFD28D), width: 1.5),
            ),
            child: const Text(
              'à¥',
              style: TextStyle(
                color: Color(0xFFFFE2B8),
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Seekho Sanatan',
            style: text.headlineSmall?.copyWith(
              color: _cream,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'LEGAL & INFORMATION',
            style: text.labelSmall?.copyWith(
              color: const Color(0xFFFFD28D),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Clear answers about privacy, content, copyright, and support â€” '
            'readable on any screen.',
            style: text.bodyMedium?.copyWith(
              color: const Color(0xFFFFF0DC),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalDocumentTile extends StatelessWidget {
  const _LegalDocumentTile({required this.document, required this.onTap});

  final LegalDocument document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      leading: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _saffronSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(document.icon, color: _saffronInk, size: 23),
      ),
      title: Text(
        document.title,
        style: const TextStyle(
          color: _maroon,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(
          document.subtitle,
          style: const TextStyle(
            color: _maroonSoft,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: _saffronInk),
    );
  }
}
