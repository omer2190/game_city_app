import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Tracks whether the app window is alive and in the foreground.
///
/// Background pollers (chat, room list, friends) must check
/// [shouldPausePolling] before firing and skip the tick when the app is
/// paused, hidden or detached.
///
/// Why this matters on Windows: every HTTP completion is posted to the
/// platform thread. When the window is destroyed (or the app is closing) those
/// posts fail and the embedder floods the console with
/// `task_runner_window.cc(106) Failed to post message to main thread`.
class AppLifecycleService extends GetxService with WidgetsBindingObserver {
  static AppLifecycleService get to => Get.find<AppLifecycleService>();

  final RxBool _isForeground = true.obs;

  /// Whether the app is visible and receiving frames.
  bool get isForeground => _isForeground.value;

  /// True when background polling should be skipped for this tick.
  bool get shouldPausePolling => !_isForeground.value;

  AppLifecycleService init() {
    WidgetsBinding.instance.addObserver(this);
    return this;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
      case AppLifecycleState.inactive:
        _isForeground.value = true;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _isForeground.value = false;
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}

/// Convenience guard for polling loops.
///
/// Returns `true` when it is safe to perform background network work.
bool canPollInBackground() {
  if (!Get.isRegistered<AppLifecycleService>()) return true;
  return !AppLifecycleService.to.shouldPausePolling;
}
