import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/widgets/animations/app_cross_fade.dart';
import 'package:sana/core/widgets/controls/app_back_button.dart';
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
    final scaffoldColor = context.colors.scaffoldBackgroundColor;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: scaffoldColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: false,
            leading: AppBackButton(
              onPressed: () {
                if (context.canPop()) context.pop();
              },
            ),
            title: Text(
              l10n.qiblaHeader,
              style: AppTextStyles.font16W700Primary(context),
              maxLines: AppConstants.max1,
              overflow: TextOverflow.ellipsis,
            ),
            centerTitle: true,
          ),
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
                          QiblaInitial() ||
                          QiblaLoading() => const QiblaLoadingSkeleton(),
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
                              if (context.canPop()) context.pop();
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
