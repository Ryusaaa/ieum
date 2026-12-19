import 'package:flutter/material.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

class IeumScreen extends StatelessWidget {
  const IeumScreen({
    super.key,
    this.appBar,
    this.header,
    required this.body,
    this.bottomAction,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.all(IeumSpace.m),
    this.scrollable = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget? header;
  final Widget body;
  final Widget? bottomAction;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: appBar,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  IeumSpace.m,
                  IeumSpace.s,
                  IeumSpace.m,
                  0,
                ),
                child: header!,
              ),
            Expanded(
              child: scrollable
                  ? SingleChildScrollView(
                      padding: padding,
                      child: body,
                    )
                  : Padding(
                      padding: padding,
                      child: body,
                    ),
            ),
            if (bottomAction != null)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  IeumSpace.m,
                  IeumSpace.s,
                  IeumSpace.m,
                  IeumSpace.m,
                ),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  border: Border(top: BorderSide(color: tokens.border)),
                ),
                child: bottomAction!,
              ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
