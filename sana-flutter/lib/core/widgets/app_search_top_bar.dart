import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_top_bar.dart';
import 'package:sana/core/widgets/controls/app_icon_button.dart';
import 'package:sana/core/widgets/controls/app_text_field.dart';

class AppSearchTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppSearchTopBar({
    required this.title,
    required this.searchHintText,
    required this.searchLabel,
    required this.clearSearchLabel,
    required this.controller,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onStopSearch,
    required this.onStartSearch,
    this.onBackPressed,
    this.showBack = true,
    this.inputFormatters,
    this.maxLines = AppConstants.max1,
    super.key,
  });

  final String title;
  final String searchHintText;
  final String searchLabel;
  final String clearSearchLabel;
  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onStopSearch;
  final VoidCallback onStartSearch;
  final VoidCallback? onBackPressed;
  final bool showBack;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return AppTopBar(
      title: title,
      showBack: showBack,
      onBackPressed: isSearching ? onStopSearch : onBackPressed,
      titleWidget: isSearching
          ? AppTextField(
              controller: controller,
              hintText: searchHintText,
              autofocus: true,
              maxLines: maxLines,
              inputFormatters: inputFormatters,
              onChanged: onSearchChanged,
            )
          : null,
      trailing: AppIconButton(
        icon: isSearching ? AppIcons.close : AppIcons.search,
        semanticLabel: isSearching ? clearSearchLabel : searchLabel,
        onPressed: isSearching ? onStopSearch : onStartSearch,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
