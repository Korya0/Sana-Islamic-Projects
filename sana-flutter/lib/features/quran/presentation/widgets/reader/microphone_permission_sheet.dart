import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_settings/app_settings_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';

/// Bottom-sheet body guiding the user to grant microphone permission for
/// tasmee mode or open app settings when permanently denied.
class MicrophonePermissionSheet extends StatefulWidget {
  const MicrophonePermissionSheet({
    super.key,
    required this.microphonePermissionService,
    required this.appSettingsService,
    required this.initialStatus,
    required this.onGranted,
  });

  final MicrophonePermissionService microphonePermissionService;
  final AppSettingsService appSettingsService;
  final MicrophonePermissionStatus initialStatus;
  final VoidCallback onGranted;

  @override
  State<MicrophonePermissionSheet> createState() =>
      _MicrophonePermissionSheetState();
}

class _MicrophonePermissionSheetState extends State<MicrophonePermissionSheet>
    with WidgetsBindingObserver {
  late bool _showDeniedState =
      widget.initialStatus == MicrophonePermissionStatus.permanentlyDenied ||
      widget.initialStatus == MicrophonePermissionStatus.restricted;
  bool _isRequesting = false;
  bool _isRechecking = false;
  bool _waitingForSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForSettings) {
      unawaited(_recheckPermission());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_showDeniedState) {
      return AppStateContent(
        icon: AppIcons.microphone,
        iconColor: context.colors.errorText,
        title: l10n.microphoneDeniedTitle,
        steps: [
          l10n.permissionDeniedOpenSettings,
          l10n.permissionDeniedPermissions,
          l10n.microphoneDeniedSearch,
          l10n.permissionDeniedAllow,
        ],
        buttonLabel: l10n.openSettings,
        onPressed: () => unawaited(_openSettings()),
        variant: AppStateVariant.sheet,
      );
    }

    return AppStateContent(
      icon: AppIcons.microphone,
      title: l10n.microphonePermissionTitle,
      message: l10n.microphonePermissionStep,
      buttonLabel: l10n.microphoneAllow,
      onPressed: () => unawaited(_requestPermission()),
      variant: AppStateVariant.sheet,
    );
  }

  Future<void> _requestPermission() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);
    final result = await widget.microphonePermissionService.requestPermission();
    if (!mounted) return;

    switch (result) {
      case Success(value: MicrophonePermissionStatus.granted):
        _closeSheet();
        widget.onGranted();
      case Success(
        value: MicrophonePermissionStatus.permanentlyDenied ||
            MicrophonePermissionStatus.restricted,
      ):
        setState(() => _showDeniedState = true);
      case Success():
        break;
      case FailureResult(:final failure):
        AppToast.showError(context, failure);
    }

    if (mounted) setState(() => _isRequesting = false);
  }

  void _closeSheet() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent || !route.canPop) return;
    Navigator.of(context).pop();
  }

  Future<void> _openSettings() async {
    if (_isRequesting) return;
    setState(() => _isRequesting = true);
    _waitingForSettings = true;
    final result = await widget.appSettingsService.openAppSettings();
    if (!mounted) return;

    switch (result) {
      case Success():
        break;
      case FailureResult(:final failure):
        _waitingForSettings = false;
        AppToast.showError(context, failure);
    }

    if (mounted) setState(() => _isRequesting = false);
  }

  Future<void> _recheckPermission() async {
    if (_isRechecking || _isRequesting) return;
    _isRechecking = true;
    _waitingForSettings = false;
    try {
      final result = await widget.microphonePermissionService.checkPermission();
      if (!mounted) return;

      switch (result) {
        case Success(value: MicrophonePermissionStatus.granted):
          _closeSheet();
          widget.onGranted();
        case Success(
          value: MicrophonePermissionStatus.permanentlyDenied ||
              MicrophonePermissionStatus.restricted,
        ):
          setState(() => _showDeniedState = true);
        case Success():
          break;
        case FailureResult(:final failure):
          AppToast.showError(context, failure);
      }
    } finally {
      _isRechecking = false;
    }
  }
}
