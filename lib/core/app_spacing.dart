import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double pageHorizontal = 20;
  static const double pageTop = 16;
  static const double pageBottom = 24;
  static const double compact = 8;
  static const double item = 12;
  static const double section = 24;
  static const double cardPadding = 20;
  static const double cardGap = 12;
  static const double fieldGap = 16;
  static const double cornerRadius = 18;
  static const double fieldRadius = 14;
  static const double floatingActionClearance = 88;

  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(
    pageHorizontal,
    pageTop,
    pageHorizontal,
    pageBottom,
  );
}
