import 'package:flutter/material.dart';
import 'package:sana/core/widgets/app_delayed_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/app_top_bar.dart';
import 'package:sana/core/widgets/states/app_state_content.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_content.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_loading_skeleton.dart';

class QiblaView extends StatelessWidget {
  const QiblaView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: l10n.qiblaHeader),
      body: CustomScrollView(
        slivers: [
          SliverLayoutBuilder(
            builder: (context, sliverConstraints) {
              final fillHeight =
                  sliverConstraints.remainingPaintExtent - context.screenBottom;
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: context.screenBottom,
                  ),
                  child: BlocBuilder<QiblaCubit, QiblaState>(
                    builder: (context, state) => AppCrossFade(
                      duration: AppDurations.ms200,
                      child: KeyedSubtree(
                        key: ValueKey(switch (state) {
                          QiblaInitial() || QiblaLoading() => QiblaLoading,
                          _ => state.runtimeType,
                        }),
                        child: switch (state) {
                          QiblaInitial() || QiblaLoading() => const AppDelayedSkeleton(
                            loading: true,
                            skeleton: QiblaLoadingSkeleton(),
                            child: SizedBox.shrink(),
                          ),
                          QiblaPermission() => AppStateContent(
                            icon: AppIcons.location,
                            title: l10n.qiblaPermissionTitle,
                            steps: [
                              l10n.qiblaPermissionStep1,
                              l10n.qiblaPermissionStep2,
                            ],
                            buttonLabel: l10n.qiblaAllow,
                            onPressed: context
                                .read<QiblaCubit>()
                                .requestPermission,
                            fillHeight: fillHeight,
                          ),
                          QiblaCompass() => QiblaCompassContent(state: state),
                          QiblaDenied() => AppStateContent(
                            icon: AppIcons.locationOff,
                            title: l10n.locationPermissionDeniedTitle,
                            steps: [
                              l10n.permissionDeniedOpenSettings,
                              l10n.permissionDeniedPermissions,
                              l10n.qiblaDeniedStep3,
                              l10n.permissionDeniedAllow,
                            ],
                            buttonLabel: l10n.openSettings,
                            onPressed: context
                                .read<QiblaCubit>()
                                .openAppSettings,
                            fillHeight: fillHeight,
                          ),
                          QiblaFailed() => AppStateContent(
                            icon: AppIcons.gpsNotFixed,
                            title: l10n.locationUnavailableTitle,
                            steps: [
                              l10n.qiblaFailedStep1,
                              l10n.qiblaFailedStep2,
                            ],
                            buttonLabel: l10n.qiblaOpenLocationSettings,
                            onPressed: context
                                .read<QiblaCubit>()
                                .openLocationSettings,
                            fillHeight: fillHeight,
                          ),
                          QiblaUnsupported() => AppStateContent(
                            icon: AppIcons.compass,
                            title: l10n.qiblaUnsupportedTitle,
                            steps: [l10n.qiblaUnsupportedMessage],
                            buttonLabel: l10n.back,
                            onPressed: () {
                              if (context.canPop) context.pop();
                            },
                            fillHeight: fillHeight,
                          ),
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
