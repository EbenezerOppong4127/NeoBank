import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

@JS('window.__neobankDeferredInstallPrompt')
external JSObject? get _deferredPrompt;

@JS('window.__neobankPromptInstall')
external JSPromise<JSBoolean> _jsPromptInstall();

bool _listenerRegistered = false;

void _ensureListener() {
  if (_listenerRegistered) return;
  _listenerRegistered = true;

  // Captures the browser's install prompt event so it can be re-triggered
  // later from a custom in-app button, and exposes a JS helper to show it.
  const script = '''
    window.addEventListener('beforeinstallprompt', function (event) {
      event.preventDefault();
      window.__neobankDeferredInstallPrompt = event;
    });
    window.__neobankPromptInstall = function () {
      var deferred = window.__neobankDeferredInstallPrompt;
      if (!deferred) return Promise.resolve(false);
      deferred.prompt();
      return deferred.userChoice.then(function (choice) {
        window.__neobankDeferredInstallPrompt = null;
        return choice.outcome === 'accepted';
      });
    };
  ''';

  final scriptElement = web.HTMLScriptElement()..text = script;
  web.document.head?.appendChild(scriptElement);
}

bool isInstallPromptAvailable() {
  _ensureListener();
  return _deferredPrompt != null;
}

Future<bool> promptInstall() async {
  _ensureListener();
  if (_deferredPrompt == null) return false;
  final result = await _jsPromptInstall().toDart;
  return result.toDart;
}
