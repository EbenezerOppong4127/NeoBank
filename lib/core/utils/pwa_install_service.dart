import 'pwa_install_stub.dart' if (dart.library.js_interop) 'pwa_install_web.dart' as impl;

/// Bridges the browser's `beforeinstallprompt` event so the app can show a
/// custom "Install app" button instead of relying on the browser's own UI.
/// No-op on non-web platforms.
class PwaInstallService {
  PwaInstallService._();
  static final PwaInstallService instance = PwaInstallService._();

  /// Whether the browser has signaled the PWA is installable right now.
  bool get isAvailable => impl.isInstallPromptAvailable();

  /// Shows the native browser install prompt. Resolves to true if the user
  /// accepted the install, false otherwise or if unavailable.
  Future<bool> promptInstall() => impl.promptInstall();
}
