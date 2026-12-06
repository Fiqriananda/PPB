import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tp_flutter/controllers/user_controller.dart';
import 'package:tp_flutter/main.dart';

class _FakeUserController extends UserController {
  final StreamController<List<Map<String, dynamic>>> _streamController =
      StreamController<List<Map<String, dynamic>>>.broadcast();
  final List<Map<String, dynamic>> _items = [];

  @override
  Stream<List<Map<String, dynamic>>> streamUsers() => _streamController.stream;

  void emitCurrent() {
    _streamController.add(List<Map<String, dynamic>>.from(_items));
  }

  @override
  Future<void> createUsers(String name, String description) async {
    _items.insert(0, {
      'id': '${_items.length + 1}',
      'name': name,
      'description': description,
      'createdAt': DateTime.now().toIso8601String(),
    });
    emitCurrent();
  }

  Future<void> close() => _streamController.close();
}

void main() {
  testWidgets('Menampilkan empty state lalu menambah user secara real-time',
      (WidgetTester tester) async {
    final controller = _FakeUserController();

    await tester.pumpWidget(
      MaterialApp(home: HomePage(controller: controller)),
    );

    controller.emitCurrent();
    await tester.pumpAndSettle();

    expect(find.text('Modul 13 - Firebase'), findsOneWidget);
    expect(find.text('Belum ada data'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Tambah User Baru'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'name 1');
    await tester.enterText(find.byType(TextField).at(1), 'desc 1');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('name 1'), findsOneWidget);
    expect(find.text('desc 1'), findsOneWidget);

    await controller.close();
  });
}
