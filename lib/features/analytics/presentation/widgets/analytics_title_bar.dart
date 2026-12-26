import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_tokens.dart';
import 'analytics_title.dart';

/// Dark title strip used by loading, empty, and error states.
class AnalyticsTitleBar extends StatelessWidget {
  const AnalyticsTitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.colorTokens;
    return ColoredBox(
      color: tokens.surfaceTile1,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
          child: const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnalyticsTitle(),
          ),
        ),
      ),
    );
  }
}
