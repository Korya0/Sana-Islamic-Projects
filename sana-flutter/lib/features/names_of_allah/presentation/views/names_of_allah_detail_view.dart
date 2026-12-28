import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/router/app_navigation_extensions.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_cubit.dart';
import 'package:sana/features/names_of_allah/presentation/cubit/names_of_allah_state.dart';
import 'package:sana/features/names_of_allah/presentation/widgets/detail/name_detail_view_chrome.dart';

class NamesOfAllahDetailView extends StatefulWidget {
  const NamesOfAllahDetailView({this.initialId, this.onIdChanged, super.key});

  final int? initialId;

  /// Called whenever the shown name changes, so the route can follow it.
  final ValueChanged<int>? onIdChanged;

  @override
  State<NamesOfAllahDetailView> createState() => _NamesOfAllahDetailViewState();
}

class _NamesOfAllahDetailViewState extends State<NamesOfAllahDetailView> {
  final ScrollController _scrollController = ScrollController();

  late int? _currentId = widget.initialId;

  @override
  void didUpdateWidget(covariant NamesOfAllahDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new id from the route (deep link) restarts the shown name; the id we
    // just reported ourselves arrives back equal to [_currentId] and keeps it.
    if (oldWidget.initialId != widget.initialId &&
        widget.initialId != _currentId) {
      _currentId = widget.initialId;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectId(int id) {
    if (id == _currentId) return;
    setState(() => _currentId = id);
    widget.onIdChanged?.call(id);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(AppConstants.p0);
    }
  }

  /// Leaves the detail screen; next/previous are the only in-screen moves.
  void _handleBack() => context.popOrHome();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NamesOfAllahCubit>();

    return BlocBuilder<NamesOfAllahCubit, NamesOfAllahState>(
      builder: (context, state) {
        return NameDetailViewChrome(
          state: state,
          currentId: _currentId,
          scrollController: _scrollController,
          onBack: _handleBack,
          onSelectId: _selectId,
          onRetry: cubit.load,
        );
      },
    );
  }
}
