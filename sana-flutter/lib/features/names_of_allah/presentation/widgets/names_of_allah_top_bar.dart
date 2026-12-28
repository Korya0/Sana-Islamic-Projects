import 'package:flutter/material.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/extensions/context_extensions.dart';
import 'package:sana/core/utils/formatters/app_input_formatters.dart';
import 'package:sana/core/widgets/app_header.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';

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

    return AppTopBar(
      title: l10n.namesOfAllahTitle,
      onBackPressed: isSearching ? onStopSearch : null,
      titleWidget: isSearching
          ? AppTextField(
              controller: controller,
              hintText: l10n.namesOfAllahSearchHint,
              autofocus: true,
              maxLines: AppConstants.max1,
              inputFormatters: AppInputFormatters.arabicText(
                maxLength: AppConstants.namesSearchMaxLength,
              ),
              onChanged: onSearchChanged,
            )
          : null,
      trailing: AppIconButton(
        icon: isSearching ? AppIcons.close : AppIcons.search,
        semanticLabel: isSearching
            ? l10n.namesOfAllahClearSearch
            : l10n.namesOfAllahSearchHint,
        onPressed: isSearching ? onStopSearch : onStartSearch,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
