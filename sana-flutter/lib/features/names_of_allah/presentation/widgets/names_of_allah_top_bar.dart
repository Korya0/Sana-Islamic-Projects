import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/widgets/app_search_top_bar.dart';

class NamesOfAllahTopBar extends StatelessWidget
    implements PreferredSizeWidget {
  const NamesOfAllahTopBar({
    required this.controller,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onStopSearch,
    required this.onStartSearch,
    super.key,
  });

  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onStopSearch;
  final VoidCallback onStartSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSearchTopBar(
      title: l10n.namesOfAllahTitle,
      searchHintText: l10n.namesOfAllahSearchHint,
      searchLabel: l10n.namesOfAllahSearchHint,
      clearSearchLabel: l10n.namesOfAllahClearSearch,
      controller: controller,
      isSearching: isSearching,
      onSearchChanged: onSearchChanged,
      onStopSearch: onStopSearch,
      onStartSearch: onStartSearch,
      inputFormatters: AppInputFormatters.arabicText(
        maxLength: AppConstants.namesSearchMaxLength,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
