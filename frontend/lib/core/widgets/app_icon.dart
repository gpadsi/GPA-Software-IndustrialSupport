import 'package:flutter/material.dart';

/// Iconos locales de trazo uniforme en una cuadrícula de 24 unidades.
class AppIcon extends Icon {
  const AppIcon(
    super.icon, {
    super.key,
    super.size,
    super.color,
    super.semanticLabel,
  });
  static final _paths = <IconData, Path>{};

  @override
  Widget build(BuildContext context) {
    final factory = switch (icon) {
      Icons.space_dashboard_outlined => _glyph0,
      Icons.sticky_note_2_outlined => _glyph1,
      Icons.account_tree_outlined => _glyph2,
      Icons.business_outlined => _glyph3,
      Icons.place_outlined => _glyph4,
      Icons.warehouse_outlined => _glyph5,
      Icons.grid_view_outlined => _glyph6,
      Icons.people_outline => _glyph7,
      Icons.badge_outlined => _glyph8,
      Icons.supervisor_account_outlined => _glyph9,
      Icons.checklist_outlined => _glyph10,
      Icons.work_outline => _glyph11,
      Icons.assignment_ind_outlined => _glyph12,
      Icons.event_available_outlined => _glyph13,
      Icons.person_search_outlined => _glyph14,
      Icons.date_range_outlined => _glyph15,
      Icons.schedule_outlined => _glyph16,
      Icons.event_note_outlined => _glyph17,
      Icons.person_pin_circle_outlined => _glyph18,
      Icons.timelapse_outlined => _glyph19,
      Icons.insights_outlined => _glyph20,
      Icons.forum_outlined => _glyph21,
      Icons.add || Icons.add_rounded => _glyph22,
      Icons.refresh || Icons.refresh_rounded => _glyph23,
      Icons.unfold_more_rounded => _glyph24,
      Icons.keyboard_double_arrow_left_rounded => _glyph25,
      Icons.close_rounded || Icons.close => _glyph26,
      Icons.keyboard_double_arrow_right_rounded => _expand,
      Icons.edit_outlined => _edit,
      Icons.more_horiz => _more,
      Icons.search_rounded => _search,
      Icons.keyboard_arrow_down_rounded => _down,
      Icons.error_outline => _fieldError,
      Icons.info_outline => _fieldError,
      Icons.warning_amber_rounded => _warning,
      Icons.calendar_today_outlined => _calendar,
      Icons.arrow_forward_rounded || Icons.arrow_forward => _arrowForward,
      Icons.visibility_outlined => _eye,
      Icons.visibility_off_outlined => _eyeOff,
      Icons.chevron_left_rounded => _chevronLeft,
      Icons.chevron_right_rounded => _chevronRight,
      Icons.arrow_upward => _arrowUp,
      Icons.arrow_downward => _arrowDown,
      Icons.inbox_outlined => _inbox,
      Icons.search_off_rounded => _searchOff,
      _ => null,
    };
    if (factory == null) return super.build(context);
    final path = _paths.putIfAbsent(icon!, factory);
    final theme = IconTheme.of(context);
    final effectiveColor =
        color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        // Centrado a su tamaño, como Icon: dentro de una caja fija (el prefijo
        // de un campo) no se estira.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox.square(
            dimension: size ?? theme.size ?? 24,
            child: CustomPaint(
              painter: _StrokeIconPainter(
                path,
                effectiveColor.withValues(
                  alpha: effectiveColor.a * (theme.opacity ?? 1),
                ),
                filled: icon == Icons.more_horiz,
                strokeWidth: icon == Icons.error_outline ? 2 : 1.75,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Path _glyph0() => Path()
    ..moveTo(4, 3)
    ..lineTo(9, 3)
    ..cubicTo(9.5522847, 3, 10, 3.4477153, 10, 4)
    ..lineTo(10, 11)
    ..cubicTo(10, 11.552285, 9.5522847, 12, 9, 12)
    ..lineTo(4, 12)
    ..cubicTo(3.4477153, 12, 3, 11.552285, 3, 11)
    ..lineTo(3, 4)
    ..cubicTo(3, 3.4477153, 3.4477153, 3, 4, 3)
    ..close()
    ..moveTo(15, 3)
    ..lineTo(20, 3)
    ..cubicTo(20.552285, 3, 21, 3.4477153, 21, 4)
    ..lineTo(21, 7)
    ..cubicTo(21, 7.5522847, 20.552285, 8, 20, 8)
    ..lineTo(15, 8)
    ..cubicTo(14.447715, 8, 14, 7.5522847, 14, 7)
    ..lineTo(14, 4)
    ..cubicTo(14, 3.4477153, 14.447715, 3, 15, 3)
    ..close()
    ..moveTo(15, 12)
    ..lineTo(20, 12)
    ..cubicTo(20.552285, 12, 21, 12.447715, 21, 13)
    ..lineTo(21, 20)
    ..cubicTo(21, 20.552285, 20.552285, 21, 20, 21)
    ..lineTo(15, 21)
    ..cubicTo(14.447715, 21, 14, 20.552285, 14, 20)
    ..lineTo(14, 13)
    ..cubicTo(14, 12.447715, 14.447715, 12, 15, 12)
    ..close()
    ..moveTo(4, 16)
    ..lineTo(9, 16)
    ..cubicTo(9.5522847, 16, 10, 16.447715, 10, 17)
    ..lineTo(10, 20)
    ..cubicTo(10, 20.552285, 9.5522847, 21, 9, 21)
    ..lineTo(4, 21)
    ..cubicTo(3.4477153, 21, 3, 20.552285, 3, 20)
    ..lineTo(3, 17)
    ..cubicTo(3, 16.447715, 3.4477153, 16, 4, 16)
    ..close();

  static Path _glyph1() => Path()
    ..moveTo(15.5, 3)
    ..lineTo(5, 3)
    ..cubicTo(3.8954305, 3, 3, 3.8954305, 3, 5)
    ..lineTo(3, 19)
    ..cubicTo(3, 20.104569, 3.8954305, 21, 5, 21)
    ..lineTo(19, 21)
    ..cubicTo(20.104569, 21, 21, 20.104569, 21, 19)
    ..lineTo(21, 8.5)
    ..lineTo(15.5, 3)
    ..close()
    ..moveTo(15, 3)
    ..lineTo(15, 9)
    ..lineTo(21, 9);

  static Path _glyph2() => Path()
    ..moveTo(10, 2)
    ..lineTo(14, 2)
    ..cubicTo(14.552285, 2, 15, 2.4477153, 15, 3)
    ..lineTo(15, 6)
    ..cubicTo(15, 6.5522847, 14.552285, 7, 14, 7)
    ..lineTo(10, 7)
    ..cubicTo(9.4477153, 7, 9, 6.5522847, 9, 6)
    ..lineTo(9, 3)
    ..cubicTo(9, 2.4477153, 9.4477153, 2, 10, 2)
    ..close()
    ..moveTo(3, 17)
    ..lineTo(7, 17)
    ..cubicTo(7.5522847, 17, 8, 17.447715, 8, 18)
    ..lineTo(8, 21)
    ..cubicTo(8, 21.552285, 7.5522847, 22, 7, 22)
    ..lineTo(3, 22)
    ..cubicTo(2.4477153, 22, 2, 21.552285, 2, 21)
    ..lineTo(2, 18)
    ..cubicTo(2, 17.447715, 2.4477153, 17, 3, 17)
    ..close()
    ..moveTo(17, 17)
    ..lineTo(21, 17)
    ..cubicTo(21.552285, 17, 22, 17.447715, 22, 18)
    ..lineTo(22, 21)
    ..cubicTo(22, 21.552285, 21.552285, 22, 21, 22)
    ..lineTo(17, 22)
    ..cubicTo(16.447715, 22, 16, 21.552285, 16, 21)
    ..lineTo(16, 18)
    ..cubicTo(16, 17.447715, 16.447715, 17, 17, 17)
    ..close()
    ..moveTo(12, 7)
    ..lineTo(12, 14)
    ..moveTo(5, 17)
    ..lineTo(5, 14)
    ..lineTo(19, 14)
    ..lineTo(19, 17);

  static Path _glyph3() => Path()
    ..moveTo(6, 22)
    ..lineTo(6, 4)
    ..cubicTo(6, 2.8954305, 6.8954305, 2, 8, 2)
    ..lineTo(16, 2)
    ..cubicTo(17.104569, 2, 18, 2.8954305, 18, 4)
    ..lineTo(18, 22)
    ..lineTo(6, 22)
    ..close()
    ..moveTo(6, 12)
    ..lineTo(4, 12)
    ..cubicTo(2.8954305, 12, 2, 12.895431, 2, 14)
    ..lineTo(2, 20)
    ..cubicTo(2, 21.104569, 2.8954305, 22, 4, 22)
    ..lineTo(6, 22)
    ..moveTo(18, 9)
    ..lineTo(20, 9)
    ..cubicTo(21.104569, 9, 22, 9.8954305, 22, 11)
    ..lineTo(22, 20)
    ..cubicTo(22, 21.104569, 21.104569, 22, 20, 22)
    ..lineTo(18, 22)
    ..moveTo(10, 6)
    ..lineTo(14, 6)
    ..moveTo(10, 10)
    ..lineTo(14, 10)
    ..moveTo(10, 14)
    ..lineTo(14, 14)
    ..moveTo(10, 18)
    ..lineTo(14, 18);

  static Path _glyph4() => Path()
    ..moveTo(20, 10)
    ..cubicTo(20, 16, 12, 22, 12, 22)
    ..cubicTo(12, 22, 4, 16, 4, 10)
    ..cubicTo(4, 5.581722, 7.581722, 2, 12, 2)
    ..cubicTo(16.418278, 2, 20, 5.581722, 20, 10)
    ..close()
    ..moveTo(9, 10)
    ..cubicTo(9, 8.3431458, 10.343146, 7, 12, 7)
    ..cubicTo(13.656854, 7, 15, 8.3431458, 15, 10)
    ..cubicTo(15, 11.656854, 13.656854, 13, 12, 13)
    ..cubicTo(10.343146, 13, 9, 11.656854, 9, 10);

  static Path _glyph5() => Path()
    ..moveTo(22, 8.35)
    ..lineTo(22, 20)
    ..cubicTo(22, 21.104569, 21.104569, 22, 20, 22)
    ..lineTo(4, 22)
    ..cubicTo(2.8954305, 22, 2, 21.104569, 2, 20)
    ..lineTo(2, 8.35)
    ..cubicTo(1.9992066, 7.5303923, 2.4985579, 6.7932546, 3.26, 6.49)
    ..lineTo(11.26, 3.29)
    ..cubicTo(11.735184, 3.1007513, 12.264816, 3.1007513, 12.74, 3.29)
    ..lineTo(20.74, 6.49)
    ..cubicTo(21.501442, 6.7932546, 22.000793, 7.5303923, 22, 8.35)
    ..close()
    ..moveTo(6, 18)
    ..lineTo(18, 18)
    ..moveTo(6, 14)
    ..lineTo(18, 14)
    ..moveTo(6, 22)
    ..lineTo(6, 10)
    ..lineTo(18, 10)
    ..lineTo(18, 22);

  static Path _glyph6() => Path()
    ..moveTo(4, 3)
    ..lineTo(9, 3)
    ..cubicTo(9.5522847, 3, 10, 3.4477153, 10, 4)
    ..lineTo(10, 9)
    ..cubicTo(10, 9.5522847, 9.5522847, 10, 9, 10)
    ..lineTo(4, 10)
    ..cubicTo(3.4477153, 10, 3, 9.5522847, 3, 9)
    ..lineTo(3, 4)
    ..cubicTo(3, 3.4477153, 3.4477153, 3, 4, 3)
    ..close()
    ..moveTo(15, 3)
    ..lineTo(20, 3)
    ..cubicTo(20.552285, 3, 21, 3.4477153, 21, 4)
    ..lineTo(21, 9)
    ..cubicTo(21, 9.5522847, 20.552285, 10, 20, 10)
    ..lineTo(15, 10)
    ..cubicTo(14.447715, 10, 14, 9.5522847, 14, 9)
    ..lineTo(14, 4)
    ..cubicTo(14, 3.4477153, 14.447715, 3, 15, 3)
    ..close()
    ..moveTo(15, 14)
    ..lineTo(20, 14)
    ..cubicTo(20.552285, 14, 21, 14.447715, 21, 15)
    ..lineTo(21, 20)
    ..cubicTo(21, 20.552285, 20.552285, 21, 20, 21)
    ..lineTo(15, 21)
    ..cubicTo(14.447715, 21, 14, 20.552285, 14, 20)
    ..lineTo(14, 15)
    ..cubicTo(14, 14.447715, 14.447715, 14, 15, 14)
    ..close()
    ..moveTo(4, 14)
    ..lineTo(9, 14)
    ..cubicTo(9.5522847, 14, 10, 14.447715, 10, 15)
    ..lineTo(10, 20)
    ..cubicTo(10, 20.552285, 9.5522847, 21, 9, 21)
    ..lineTo(4, 21)
    ..cubicTo(3.4477153, 21, 3, 20.552285, 3, 20)
    ..lineTo(3, 15)
    ..cubicTo(3, 14.447715, 3.4477153, 14, 4, 14)
    ..close();

  static Path _glyph7() => Path()
    ..moveTo(16, 21)
    ..lineTo(16, 19)
    ..cubicTo(16, 16.790861, 14.209139, 15, 12, 15)
    ..lineTo(6, 15)
    ..cubicTo(3.790861, 15, 2, 16.790861, 2, 19)
    ..lineTo(2, 21)
    ..moveTo(5, 7)
    ..cubicTo(5, 4.790861, 6.790861, 3, 9, 3)
    ..cubicTo(11.209139, 3, 13, 4.790861, 13, 7)
    ..cubicTo(13, 9.209139, 11.209139, 11, 9, 11)
    ..cubicTo(6.790861, 11, 5, 9.209139, 5, 7)
    ..moveTo(22, 21)
    ..lineTo(22, 19)
    ..cubicTo(21.99864, 17.177118, 20.764999, 15.58572, 19, 15.13)
    ..moveTo(16, 3.13)
    ..cubicTo(17.769915, 3.5831698, 19.007843, 5.1779911, 19.007843, 7.005)
    ..cubicTo(19.007843, 8.8320089, 17.769915, 10.42683, 16, 10.88);

  static Path _glyph8() => Path()
    ..moveTo(5, 4)
    ..lineTo(19, 4)
    ..cubicTo(20.104569, 4, 21, 4.8954305, 21, 6)
    ..lineTo(21, 18)
    ..cubicTo(21, 19.104569, 20.104569, 20, 19, 20)
    ..lineTo(5, 20)
    ..cubicTo(3.8954305, 20, 3, 19.104569, 3, 18)
    ..lineTo(3, 6)
    ..cubicTo(3, 4.8954305, 3.8954305, 4, 5, 4)
    ..close()
    ..moveTo(7, 10)
    ..cubicTo(7, 8.8954305, 7.8954305, 8, 9, 8)
    ..cubicTo(10.104569, 8, 11, 8.8954305, 11, 10)
    ..cubicTo(11, 11.104569, 10.104569, 12, 9, 12)
    ..cubicTo(7.8954305, 12, 7, 11.104569, 7, 10)
    ..moveTo(15, 9)
    ..lineTo(18, 9)
    ..moveTo(15, 13)
    ..lineTo(18, 13)
    ..moveTo(6, 16)
    ..cubicTo(6.6, 14.6, 7.7, 14, 9, 14)
    ..cubicTo(10.3, 14, 11.4, 14.6, 12, 16);

  static Path _glyph9() => Path()
    ..moveTo(6, 7)
    ..cubicTo(6, 4.790861, 7.790861, 3, 10, 3)
    ..cubicTo(12.209139, 3, 14, 4.790861, 14, 7)
    ..cubicTo(14, 9.209139, 12.209139, 11, 10, 11)
    ..cubicTo(7.790861, 11, 6, 9.209139, 6, 7)
    ..moveTo(3, 21)
    ..lineTo(3, 20)
    ..cubicTo(3.0083975, 17.604132, 4.2415574, 15.37899, 6.2686934, 14.101894)
    ..cubicTo(8.2958294, 12.824799, 10.835308, 12.673178, 13, 13.7)
    ..moveTo(16, 19)
    ..lineTo(18, 21)
    ..lineTo(22, 17);

  static Path _glyph10() => Path()
    ..moveTo(3, 7)
    ..lineTo(5, 9)
    ..lineTo(9, 5)
    ..moveTo(3, 17)
    ..lineTo(5, 19)
    ..lineTo(9, 15)
    ..moveTo(13, 6)
    ..lineTo(21, 6)
    ..moveTo(13, 12)
    ..lineTo(21, 12)
    ..moveTo(13, 18)
    ..lineTo(21, 18);

  static Path _glyph11() => Path()
    ..moveTo(4, 7)
    ..lineTo(20, 7)
    ..cubicTo(21.104569, 7, 22, 7.8954305, 22, 9)
    ..lineTo(22, 19)
    ..cubicTo(22, 20.104569, 21.104569, 21, 20, 21)
    ..lineTo(4, 21)
    ..cubicTo(2.8954305, 21, 2, 20.104569, 2, 19)
    ..lineTo(2, 9)
    ..cubicTo(2, 7.8954305, 2.8954305, 7, 4, 7)
    ..close()
    ..moveTo(16, 21)
    ..lineTo(16, 5)
    ..cubicTo(16, 3.8954305, 15.104569, 3, 14, 3)
    ..lineTo(10, 3)
    ..cubicTo(8.8954305, 3, 8, 3.8954305, 8, 5)
    ..lineTo(8, 21);

  static Path _glyph12() => Path()
    ..moveTo(9, 2)
    ..lineTo(15, 2)
    ..cubicTo(15.552285, 2, 16, 2.4477153, 16, 3)
    ..lineTo(16, 5)
    ..cubicTo(16, 5.5522847, 15.552285, 6, 15, 6)
    ..lineTo(9, 6)
    ..cubicTo(8.4477153, 6, 8, 5.5522847, 8, 5)
    ..lineTo(8, 3)
    ..cubicTo(8, 2.4477153, 8.4477153, 2, 9, 2)
    ..close()
    ..moveTo(16, 4)
    ..lineTo(18, 4)
    ..cubicTo(19.104569, 4, 20, 4.8954305, 20, 6)
    ..lineTo(20, 20)
    ..cubicTo(20, 21.104569, 19.104569, 22, 18, 22)
    ..lineTo(6, 22)
    ..cubicTo(4.8954305, 22, 4, 21.104569, 4, 20)
    ..lineTo(4, 6)
    ..cubicTo(4, 4.8954305, 4.8954305, 4, 6, 4)
    ..lineTo(8, 4)
    ..moveTo(9.5, 12)
    ..cubicTo(9.5, 10.619288, 10.619288, 9.5, 12, 9.5)
    ..cubicTo(13.380712, 9.5, 14.5, 10.619288, 14.5, 12)
    ..cubicTo(14.5, 13.380712, 13.380712, 14.5, 12, 14.5)
    ..cubicTo(10.619288, 14.5, 9.5, 13.380712, 9.5, 12)
    ..moveTo(8, 18)
    ..cubicTo(8, 15.790861, 9.790861, 14, 12, 14)
    ..cubicTo(14.209139, 14, 16, 15.790861, 16, 18);

  static Path _glyph13() => Path()
    ..moveTo(5, 4)
    ..lineTo(19, 4)
    ..cubicTo(20.104569, 4, 21, 4.8954305, 21, 6)
    ..lineTo(21, 20)
    ..cubicTo(21, 21.104569, 20.104569, 22, 19, 22)
    ..lineTo(5, 22)
    ..cubicTo(3.8954305, 22, 3, 21.104569, 3, 20)
    ..lineTo(3, 6)
    ..cubicTo(3, 4.8954305, 3.8954305, 4, 5, 4)
    ..close()
    ..moveTo(16, 2)
    ..lineTo(16, 6)
    ..moveTo(8, 2)
    ..lineTo(8, 6)
    ..moveTo(3, 10)
    ..lineTo(21, 10)
    ..moveTo(9, 16)
    ..lineTo(11, 18)
    ..lineTo(15, 14);

  static Path _glyph14() => Path()
    ..moveTo(6, 7)
    ..cubicTo(6, 4.790861, 7.790861, 3, 10, 3)
    ..cubicTo(12.209139, 3, 14, 4.790861, 14, 7)
    ..cubicTo(14, 9.209139, 12.209139, 11, 10, 11)
    ..cubicTo(7.790861, 11, 6, 9.209139, 6, 7)
    ..moveTo(10.3, 15)
    ..lineTo(7, 15)
    ..cubicTo(4.790861, 15, 3, 16.790861, 3, 19)
    ..lineTo(3, 21)
    ..moveTo(14, 17)
    ..cubicTo(14, 15.343146, 15.343146, 14, 17, 14)
    ..cubicTo(18.656854, 14, 20, 15.343146, 20, 17)
    ..cubicTo(20, 18.656854, 18.656854, 20, 17, 20)
    ..cubicTo(15.343146, 20, 14, 18.656854, 14, 17)
    ..moveTo(21, 21)
    ..lineTo(19.1, 19.1);

  static Path _glyph15() => Path()
    ..moveTo(5, 4)
    ..lineTo(19, 4)
    ..cubicTo(20.104569, 4, 21, 4.8954305, 21, 6)
    ..lineTo(21, 20)
    ..cubicTo(21, 21.104569, 20.104569, 22, 19, 22)
    ..lineTo(5, 22)
    ..cubicTo(3.8954305, 22, 3, 21.104569, 3, 20)
    ..lineTo(3, 6)
    ..cubicTo(3, 4.8954305, 3.8954305, 4, 5, 4)
    ..close()
    ..moveTo(16, 2)
    ..lineTo(16, 6)
    ..moveTo(8, 2)
    ..lineTo(8, 6)
    ..moveTo(3, 10)
    ..lineTo(21, 10)
    ..moveTo(8, 14)
    ..lineTo(8.01, 14)
    ..moveTo(12, 14)
    ..lineTo(12.01, 14)
    ..moveTo(16, 14)
    ..lineTo(16.01, 14)
    ..moveTo(8, 18)
    ..lineTo(8.01, 18)
    ..moveTo(12, 18)
    ..lineTo(12.01, 18);

  static Path _glyph16() => Path()
    ..moveTo(3, 12)
    ..cubicTo(2.9999999, 7.0294372, 7.0294372, 2.9999999, 12, 2.9999999)
    ..cubicTo(16.970563, 2.9999999, 21, 7.0294372, 21, 12)
    ..cubicTo(21, 16.970563, 16.970563, 21, 12, 21)
    ..cubicTo(7.0294372, 21, 2.9999999, 16.970563, 3, 12)
    ..moveTo(12, 7)
    ..lineTo(12, 12)
    ..lineTo(15, 14);

  static Path _glyph17() => Path()
    ..moveTo(5, 4)
    ..lineTo(19, 4)
    ..cubicTo(20.104569, 4, 21, 4.8954305, 21, 6)
    ..lineTo(21, 20)
    ..cubicTo(21, 21.104569, 20.104569, 22, 19, 22)
    ..lineTo(5, 22)
    ..cubicTo(3.8954305, 22, 3, 21.104569, 3, 20)
    ..lineTo(3, 6)
    ..cubicTo(3, 4.8954305, 3.8954305, 4, 5, 4)
    ..close()
    ..moveTo(16, 2)
    ..lineTo(16, 6)
    ..moveTo(8, 2)
    ..lineTo(8, 6)
    ..moveTo(3, 10)
    ..lineTo(21, 10)
    ..moveTo(7, 14)
    ..lineTo(12, 14)
    ..moveTo(12, 18)
    ..lineTo(17, 18);

  static Path _glyph18() => Path()
    ..moveTo(19, 10.5)
    ..cubicTo(18.2, 16, 12, 21, 12, 21)
    ..cubicTo(12, 21, 5, 15.5, 5, 10)
    ..cubicTo(4.9889709, 6.3592533, 7.7706194, 3.317881, 11.397891, 3.0047353)
    ..cubicTo(15.025162, 2.6915896, 18.286898, 5.2112308, 18.9, 8.8)
    ..moveTo(9.5, 10)
    ..cubicTo(9.5, 8.6192881, 10.619288, 7.5, 12, 7.5)
    ..cubicTo(13.380712, 7.5, 14.5, 8.6192881, 14.5, 10)
    ..cubicTo(14.5, 11.380712, 13.380712, 12.5, 12, 12.5)
    ..cubicTo(10.619288, 12.5, 9.5, 11.380712, 9.5, 10)
    ..moveTo(16, 18)
    ..lineTo(18, 20)
    ..lineTo(22, 16);

  static Path _glyph19() => Path()
    ..moveTo(4, 13)
    ..cubicTo(4, 8.581722, 7.581722, 5, 12, 5)
    ..cubicTo(16.418278, 5, 20, 8.581722, 20, 13)
    ..cubicTo(20, 17.418278, 16.418278, 21, 12, 21)
    ..cubicTo(7.581722, 21, 4, 17.418278, 4, 13)
    ..moveTo(10, 2)
    ..lineTo(14, 2)
    ..moveTo(12, 9)
    ..lineTo(12, 13)
    ..lineTo(14, 15);

  static Path _glyph20() => Path()
    ..moveTo(22, 7)
    ..lineTo(13.5, 15.5)
    ..lineTo(8.5, 10.5)
    ..lineTo(2, 17)
    ..moveTo(16, 7)
    ..lineTo(22, 7)
    ..lineTo(22, 13);

  static Path _glyph21() => Path()
    ..moveTo(21, 15)
    ..cubicTo(21, 16.104569, 20.104569, 17, 19, 17)
    ..lineTo(7, 17)
    ..lineTo(3, 21)
    ..lineTo(3, 5)
    ..cubicTo(3, 3.8954305, 3.8954305, 3, 5, 3)
    ..lineTo(19, 3)
    ..cubicTo(20.104569, 3, 21, 3.8954305, 21, 5)
    ..lineTo(21, 15)
    ..close();

  static Path _glyph22() => Path()
    ..moveTo(12, 5)
    ..lineTo(12, 19)
    ..moveTo(5, 12)
    ..lineTo(19, 12);

  static Path _glyph23() => Path()
    ..moveTo(21, 12)
    ..cubicTo(21.00378, 16.293885, 17.973714, 19.992423, 13.763018, 20.833555)
    ..cubicTo(9.5523224, 21.674687, 5.3338588, 19.42412, 3.6876785, 15.458322)
    ..cubicTo(2.0414983, 11.492524, 3.4261343, 6.9161426, 6.9947304, 4.5281342)
    ..cubicTo(10.563326, 2.1401259, 15.321873, 2.6056552, 18.36, 5.64)
    ..lineTo(21, 8)
    ..moveTo(21, 3)
    ..lineTo(21, 8)
    ..lineTo(16, 8);

  static Path _glyph24() => Path()
    ..moveTo(7, 15)
    ..lineTo(12, 20)
    ..lineTo(17, 15)
    ..moveTo(7, 9)
    ..lineTo(12, 4)
    ..lineTo(17, 9);

  static Path _glyph25() => Path()
    ..moveTo(11, 17)
    ..lineTo(6, 12)
    ..lineTo(11, 7)
    ..moveTo(18, 17)
    ..lineTo(13, 12)
    ..lineTo(18, 7);

  static Path _glyph26() => Path()
    ..moveTo(18, 6)
    ..lineTo(6, 18)
    ..moveTo(6, 6)
    ..lineTo(18, 18);
  static Path _expand() => Path()
    ..moveTo(6, 7)
    ..lineTo(11, 12)
    ..lineTo(6, 17)
    ..moveTo(13, 7)
    ..lineTo(18, 12)
    ..lineTo(13, 17);
  static Path _edit() => Path()
    ..moveTo(16.5, 3.5)
    ..cubicTo(17.328427, 2.6715729, 18.671573, 2.6715729, 19.5, 3.5)
    ..cubicTo(20.328427, 4.3284271, 20.328427, 5.6715729, 19.5, 6.5)
    ..lineTo(7, 19)
    ..lineTo(3, 20)
    ..lineTo(4, 16)
    ..lineTo(16.5, 3.5)
    ..close();

  static Path _more() => Path()
    ..moveTo(3.4, 12)
    ..cubicTo(3.4, 11.116344, 4.1163444, 10.4, 5, 10.4)
    ..cubicTo(5.8836556, 10.4, 6.6, 11.116344, 6.6, 12)
    ..cubicTo(6.6, 12.883656, 5.8836556, 13.6, 5, 13.6)
    ..cubicTo(4.1163444, 13.6, 3.4, 12.883656, 3.4, 12)
    ..moveTo(10.4, 12)
    ..cubicTo(10.4, 11.116344, 11.116344, 10.4, 12, 10.4)
    ..cubicTo(12.883656, 10.4, 13.6, 11.116344, 13.6, 12)
    ..cubicTo(13.6, 12.883656, 12.883656, 13.6, 12, 13.6)
    ..cubicTo(11.116344, 13.6, 10.4, 12.883656, 10.4, 12)
    ..moveTo(17.4, 12)
    ..cubicTo(17.4, 11.116344, 18.116344, 10.4, 19, 10.4)
    ..cubicTo(19.883656, 10.4, 20.6, 11.116344, 20.6, 12)
    ..cubicTo(20.6, 12.883656, 19.883656, 13.6, 19, 13.6)
    ..cubicTo(18.116344, 13.6, 17.4, 12.883656, 17.4, 12);

  static Path _search() => Path()
    ..moveTo(4, 11)
    ..cubicTo(3.9999999, 7.1340067, 7.1340067, 3.9999999, 11, 3.9999999)
    ..cubicTo(14.865993, 3.9999999, 18, 7.1340067, 18, 11)
    ..cubicTo(18, 14.865993, 14.865993, 18, 11, 18)
    ..cubicTo(7.1340067, 18, 3.9999999, 14.865993, 4, 11)
    ..moveTo(20, 20)
    ..lineTo(16.5, 16.5);

  static Path _down() => Path()
    ..moveTo(6, 9)
    ..lineTo(12, 15)
    ..lineTo(18, 9);
  static Path _fieldError() => Path()
    ..moveTo(3, 12)
    ..cubicTo(2.9999999, 7.0294372, 7.0294372, 2.9999999, 12, 2.9999999)
    ..cubicTo(16.970563, 2.9999999, 21, 7.0294372, 21, 12)
    ..cubicTo(21, 16.970563, 16.970563, 21, 12, 21)
    ..cubicTo(7.0294372, 21, 2.9999999, 16.970563, 3, 12)
    ..moveTo(12, 8)
    ..lineTo(12, 13)
    ..moveTo(12, 16.5)
    ..lineTo(12, 16.51);

  static Path _calendar() => Path()
    ..moveTo(5, 5)
    ..lineTo(19, 5)
    ..cubicTo(20.104569, 5, 21, 5.8954305, 21, 7)
    ..lineTo(21, 19)
    ..cubicTo(21, 20.104569, 20.104569, 21, 19, 21)
    ..lineTo(5, 21)
    ..cubicTo(3.8954305, 21, 3, 20.104569, 3, 19)
    ..lineTo(3, 7)
    ..cubicTo(3, 5.8954305, 3.8954305, 5, 5, 5)
    ..close()
    ..moveTo(16, 3)
    ..lineTo(16, 7)
    ..moveTo(8, 3)
    ..lineTo(8, 7)
    ..moveTo(3, 10)
    ..lineTo(21, 10);

  static Path _warning() => Path()
    ..moveTo(10.3, 3.9)
    ..lineTo(1.8, 18)
    ..cubicTo(
      1.44546613,
      18.6138624,
      1.44236912,
      19.3695319,
      1.79185949,
      19.9862796,
    )
    ..cubicTo(2.14134986, 20.6030273, 2.79120286, 20.9886919, 3.5, 21)
    ..lineTo(20.5, 21)
    ..cubicTo(
      21.2087971,
      20.9886919,
      21.8586501,
      20.6030273,
      22.2081405,
      19.9862796,
    )
    ..cubicTo(22.5576309, 19.3695319, 22.5545339, 18.6138624, 22.2, 18)
    ..lineTo(13.7, 3.9)
    ..cubicTo(13.3353214, 3.31156614, 12.6922751, 2.95356538, 12, 2.95356538)
    ..cubicTo(11.3077249, 2.95356538, 10.6646786, 3.31156614, 10.3, 3.9)
    ..close()
    ..moveTo(12, 9)
    ..lineTo(12, 13)
    ..moveTo(12, 17)
    ..lineTo(12, 17.01);

  static Path _arrowForward() => Path()
    ..moveTo(5, 12)
    ..lineTo(19, 12)
    ..moveTo(13, 6)
    ..lineTo(19, 12)
    ..lineTo(13, 18);

  static Path _eye() => Path()
    ..moveTo(2, 12)
    ..cubicTo(2, 12, 5.5, 5, 12, 5)
    ..cubicTo(18.5, 5, 22, 12, 22, 12)
    ..cubicTo(22, 12, 18.5, 19, 12, 19)
    ..cubicTo(5.5, 19, 2, 12, 2, 12)
    ..close()
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3));

  static Path _eyeOff() => _eye()
    ..moveTo(3, 3)
    ..lineTo(21, 21);

  static Path _chevronLeft() => Path()
    ..moveTo(15, 18)
    ..lineTo(9, 12)
    ..lineTo(15, 6);

  static Path _chevronRight() => Path()
    ..moveTo(9, 18)
    ..lineTo(15, 12)
    ..lineTo(9, 6);

  static Path _arrowUp() => Path()
    ..moveTo(12, 19)
    ..lineTo(12, 5)
    ..moveTo(5, 12)
    ..lineTo(12, 5)
    ..lineTo(19, 12);

  static Path _arrowDown() => Path()
    ..moveTo(12, 5)
    ..lineTo(12, 19)
    ..moveTo(19, 12)
    ..lineTo(12, 19)
    ..lineTo(5, 12);

  static Path _inbox() => Path()
    ..moveTo(22, 12)
    ..lineTo(16, 12)
    ..lineTo(14, 15)
    ..lineTo(10, 15)
    ..lineTo(8, 12)
    ..lineTo(2, 12)
    ..moveTo(5.5, 5)
    ..lineTo(18.5, 5)
    ..lineTo(22, 12)
    ..lineTo(22, 19)
    ..lineTo(2, 19)
    ..lineTo(2, 12)
    ..close();

  static Path _searchOff() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 7))
    ..moveTo(20, 20)
    ..lineTo(16, 16)
    ..moveTo(8.5, 8.5)
    ..lineTo(13.5, 13.5)
    ..moveTo(13.5, 8.5)
    ..lineTo(8.5, 13.5);
}

class _StrokeIconPainter extends CustomPainter {
  const _StrokeIconPainter(
    this.path,
    this.color, {
    this.filled = false,
    this.strokeWidth = 1.75,
  });
  final bool filled;
  final double strokeWidth;
  final Path path;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StrokeIconPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.path != path ||
      oldDelegate.filled != filled ||
      oldDelegate.strokeWidth != strokeWidth;
}
