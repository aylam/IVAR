import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'catalog/ivar.dart';
import 'state/fit_state.dart';
import 'screens/home_screen.dart';
import 'screens/assistant.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (e) {
    print('FAIL $e');
    exit(1);
  };
  await initializeDateFormatting();
  final key = GlobalKey();
  final tab = ValueNotifier(true);
  runApp(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            key: key,
            width: 360,
            height: 640,
            child: ValueListenableBuilder<bool>(
              valueListenable: tab,
              builder: (_, shown, __) => shown ? const HomeScreen() : const Text("Progress"),
            ),
          ),
        ),
      ),
    ),
  );
  await Future.delayed(const Duration(milliseconds: 1200));
  final labels = <String>[];
  bool expanded = false;
  BuildContext? expansion;
  ScrollPosition? scroll;
  void visit(Element e) {
    final w = e.widget;
    if (w is ExpansionTile) {
      expansion = e;
    }
    if (w is ErrorWidget) throw StateError("Blank widget");
    if (w is Text && w.data != null) labels.add(w.data!);
    if (w is Scrollable && w.axisDirection == AxisDirection.down)
      scroll ??= (e as StatefulElement).state is ScrollableState
          ? ((e as StatefulElement).state as ScrollableState).position
          : null;
    e.visitChildren(visit);
  }

  for (var p = 0; p < 7; p++) {
    fit.selectIvarPlan(p);
    await Future.delayed(const Duration(milliseconds: 150));
    labels.clear();
    visit(key.currentContext! as Element);
    final title = ivarData['catalog'][p][0];
    if (!labels.contains(title) ||
        !labels.contains(nextIvar().name) ||
        !labels.any((s) => s.contains('FOCUS') && s.contains(title)))
      throw Exception('wrong plan $title $labels');
    if (scroll!.maxScrollExtent <= 0) throw Exception('missing scroll');
    scroll!.jumpTo(scroll!.maxScrollExtent);
    await Future.delayed(const Duration(milliseconds: 120));
    Future<void> switchTabs() async {
      final oldOffset = scroll!.pixels;
      tab.value = false;
      await Future.delayed(const Duration(milliseconds: 180));
      scroll = null;
      labels.clear();
      tab.value = true;
      await Future.delayed(const Duration(milliseconds: 220));
      visit(key.currentContext! as Element);
      if (labels.any((s) => s.startsWith("Stronger color")) != expanded)
        throw StateError("Recovery state lost");
      if (!labels.contains("Muscle recovery map") || (scroll!.pixels - oldOffset).abs() > 1)
        throw StateError("Home restoration failed");
    }

    await switchTabs();
    scroll!.jumpTo(0);
    await Future.delayed(const Duration(milliseconds: 150));
    void toggle(Element element) {
      final w = element.widget;
      if (w is ListTile) {
        w.onTap!();
        return;
      }
      element.visitChildren(toggle);
    }

    toggle(expansion! as Element);
    expanded = !expanded;
    await Future.delayed(const Duration(milliseconds: 380));
    scroll!.jumpTo(120);
    await Future.delayed(const Duration(milliseconds: 160));
    await switchTabs();
    scroll!.jumpTo(0);
    await Future.delayed(const Duration(milliseconds: 120));
    labels.clear();
    visit(key.currentContext! as Element);
    if (!labels.contains(title) || !labels.contains(nextIvar().name)) throw Exception('lost after scroll');
    print('PASS $title · ${nextIvar().name}');
  }
  for (int i = 108; i < 135; i++) {
    final ex = fit.exerciseById(ivarIds[i])!;
    if (ex.art.isEmpty || ex.steps.isEmpty) throw Exception(ex.name);
  }
  print('PASS all 27 movements have native guides');
  exit(0);
}
