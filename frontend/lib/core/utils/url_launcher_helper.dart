import 'dart:typed_data';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// URL launcher helper for web
class UrlLauncherHelper {
  UrlLauncherHelper._();

  /// Download image from URL
  static Future<void> downloadImage(String url, String fileName) async {
    final anchor = html.AnchorElement(href: url)
      ..target = 'blank'
      ..download = fileName;
    anchor.click();
  }

  /// Download image from bytes
  static void downloadImageFromBytes(Uint8List bytes, String fileName) {
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..target = 'blank'
      ..download = fileName;
    anchor.click();
    html.Url.revokeObjectUrl(url);
  }

  /// Open URL in new tab
  static void openUrl(String url) {
    html.window.open(url, '_blank');
  }
}
