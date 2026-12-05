import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui';

@JS('window')
external JSObject get _window;

@JS('document')
external JSObject get _document;

/// Listens to browser tab visibility / focus events on Web so switching back
/// from another app or phone lock screen immediately triggers Realtime sync.
VoidCallback registerWebVisibilityResume(VoidCallback onResume) {
  try {
    void onVisible(JSAny? _) {
      try {
        final state =
            _document.getProperty<JSString?>('visibilityState'.toJS)?.toDart;
        if (state == null || state == 'visible') {
          onResume();
        }
      } catch (_) {}
    }

    void onFocus(JSAny? _) => onResume();

    final visFn = onVisible.toJS;
    final focusFn = onFocus.toJS;
    _document.callMethod<JSAny?>(
      'addEventListener'.toJS,
      'visibilitychange'.toJS,
      visFn,
    );
    _window.callMethod<JSAny?>('addEventListener'.toJS, 'focus'.toJS, focusFn);

    return () {
      try {
        _document.callMethod<JSAny?>(
          'removeEventListener'.toJS,
          'visibilitychange'.toJS,
          visFn,
        );
        _window.callMethod<JSAny?>(
          'removeEventListener'.toJS,
          'focus'.toJS,
          focusFn,
        );
      } catch (_) {}
    };
  } catch (_) {
    return () {};
  }
}

/// Fires a subtle Web Audio chime and optional Desktop/Mobile Browser Notification
/// when a new student order arrives on CIJ Mitra.
void notifyIncomingOrderOnWeb({
  required String title,
  required String body,
}) {
  _playGentleOrderChime();
  try {
    if (!_window.hasProperty('Notification'.toJS).toDart) return;
    final notifCtor = _window.getProperty<JSFunction?>('Notification'.toJS);
    if (notifCtor == null) return;
    final permission =
        notifCtor.getProperty<JSString?>('permission'.toJS)?.toDart ?? '';
    if (permission == 'granted') {
      final options = JSObject()
        ..setProperty('body'.toJS, body.toJS)
        ..setProperty('tag'.toJS, 'cij-mitra-incoming-order'.toJS);
      notifCtor.callAsConstructor<JSObject>(title.toJS, options);
    } else if (permission == 'default') {
      void onPerm(JSAny? res) {
        try {
          final granted = (res as JSString?)?.toDart == 'granted';
          if (granted) {
            final options = JSObject()
              ..setProperty('body'.toJS, body.toJS)
              ..setProperty('tag'.toJS, 'cij-mitra-incoming-order'.toJS);
            notifCtor.callAsConstructor<JSObject>(title.toJS, options);
          }
        } catch (_) {}
      }

      final promise =
          notifCtor.callMethod<JSObject?>('requestPermission'.toJS);
      promise?.callMethod<JSAny?>('then'.toJS, onPerm.toJS);
    }
  } catch (_) {}
}

void _playGentleOrderChime() {
  try {
    final audioCtor =
        _window.getProperty<JSFunction?>('AudioContext'.toJS) ??
        _window.getProperty<JSFunction?>('webkitAudioContext'.toJS);
    if (audioCtor == null) return;
    final ctx = audioCtor.callAsConstructor<JSObject>();
    final now = ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble;
    final dest = ctx.getProperty<JSObject>('destination'.toJS);

    void tone(double freq, double startOffset, double duration) {
      final osc = ctx.callMethod<JSObject>('createOscillator'.toJS);
      final gain = ctx.callMethod<JSObject>('createGain'.toJS);
      final freqParam = osc.getProperty<JSObject>('frequency'.toJS);
      final gainParam = gain.getProperty<JSObject>('gain'.toJS);
      freqParam.setProperty('value'.toJS, freq.toJS);
      gainParam.callMethod<JSAny?>(
        'setValueAtTime'.toJS,
        0.08.toJS,
        (now + startOffset).toJS,
      );
      gainParam.callMethod<JSAny?>(
        'exponentialRampToValueAtTime'.toJS,
        0.001.toJS,
        (now + startOffset + duration).toJS,
      );
      osc.callMethod<JSAny?>('connect'.toJS, gain);
      gain.callMethod<JSAny?>('connect'.toJS, dest);
      osc.callMethod<JSAny?>('start'.toJS, (now + startOffset).toJS);
      osc.callMethod<JSAny?>(
        'stop'.toJS,
        (now + startOffset + duration).toJS,
      );
    }

    tone(880.0, 0.0, 0.14);
    tone(1174.66, 0.14, 0.22);
  } catch (_) {}
}

void openExternalUrl(String url) {
  try {
    _window.callMethod<JSAny?>('open'.toJS, url.toJS, '_blank'.toJS);
  } catch (_) {}
}
