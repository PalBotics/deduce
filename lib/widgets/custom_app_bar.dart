import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? swatchAssetPath;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? foregroundColor;
  final BoxFit swatchFit;

  const CustomAppBar({
    super.key,
    required this.title,
    this.swatchAssetPath,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.foregroundColor,
    this.swatchFit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveForegroundColor = foregroundColor ?? 
        theme.appBarTheme.foregroundColor ?? 
        theme.colorScheme.onPrimary;

    return Container(
      decoration: swatchAssetPath != null
          ? BoxDecoration(
              image: DecorationImage(
                image: AssetImage(swatchAssetPath!),
                fit: swatchFit,
              ),
            )
          : BoxDecoration(
              color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary,
            ),
      child: AppBar(
        title: Text(
          title,
          style: TextStyle(
            color: effectiveForegroundColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: actions,
        leading: leading,
        automaticallyImplyLeading: automaticallyImplyLeading,
        foregroundColor: effectiveForegroundColor,
        iconTheme: IconThemeData(color: effectiveForegroundColor),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// Helper class for creating app bars with common swatch patterns
class SwatchAppBar {
  // Use your existing Foyer.png as an example swatch
  static CustomAppBar foyer({
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool automaticallyImplyLeading = true,
    Color? foregroundColor,
  }) {
    return CustomAppBar(
      title: title,
      swatchAssetPath: 'assets/images/Foyer.png',
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      foregroundColor: foregroundColor,
      swatchFit: BoxFit.cover,
    );
  }

  // Create more swatch patterns as you add PNG files
  static CustomAppBar woodGrain({
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool automaticallyImplyLeading = true,
    Color? foregroundColor,
  }) {
    return CustomAppBar(
      title: title,
      swatchAssetPath: 'assets/images/wood_grain_swatch.png', // Add this file
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      foregroundColor: foregroundColor,
      swatchFit: BoxFit.cover,
    );
  }

  static CustomAppBar brass({
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool automaticallyImplyLeading = true,
    Color? foregroundColor,
  }) {
    return CustomAppBar(
      title: title,
      swatchAssetPath: 'assets/images/brass_swatch.png', // Add this file
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      foregroundColor: foregroundColor,
      swatchFit: BoxFit.cover,
    );
  }

  // Use custom swatch
  static CustomAppBar custom({
    required String title,
    required String swatchAssetPath,
    List<Widget>? actions,
    Widget? leading,
    bool automaticallyImplyLeading = true,
    Color? foregroundColor,
    BoxFit swatchFit = BoxFit.cover,
  }) {
    return CustomAppBar(
      title: title,
      swatchAssetPath: swatchAssetPath,
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      foregroundColor: foregroundColor,
      swatchFit: swatchFit,
    );
  }
}