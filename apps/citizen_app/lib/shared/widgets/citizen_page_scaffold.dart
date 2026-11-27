import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared responsive scaffold with `SafeArea`, consistent dark app bar,
/// keyboard inset awareness, and optional pinned bottom CTA bar.
class CitizenPageScaffold extends StatelessWidget {
  const CitizenPageScaffold({
    required this.body,
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.bottomBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final hasAppBar = title != null || titleWidget != null || showBackButton;

    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: hasAppBar
          ? AppBar(
              automaticallyImplyLeading: false,
              leading: showBackButton
                  ? IconButton(
                      tooltip: 'Back',
                      icon: const Icon(CityFixIcons.back),
                      onPressed:
                          onBackPressed ??
                          () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/home');
                            }
                          },
                    )
                  : null,
              title:
                  titleWidget ??
                  (title != null
                      ? Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null),
              actions: actions,
            )
          : null,
      body: SafeArea(top: !hasAppBar, bottom: bottomBar == null, child: body),
      bottomNavigationBar: bottomBar != null
          ? Container(
              decoration: const BoxDecoration(
                color: CityFixColors.sidebarBg,
                border: Border(top: BorderSide(color: CityFixColors.border)),
              ),
              padding: EdgeInsets.only(
                left: CityFixSpacing.md,
                right: CityFixSpacing.md,
                top: CityFixSpacing.sm,
                bottom:
                    CityFixSpacing.sm + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[bottomBar!],
                ),
              ),
            )
          : null,
      floatingActionButton: floatingActionButton,
    );
  }
}
