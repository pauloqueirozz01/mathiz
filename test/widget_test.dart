import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:mathiz/screens/home/home_screen.dart';
import 'package:mathiz/screens/logic/logic_screen.dart';
import 'package:mathiz/services/history_service.dart';
import 'package:mathiz/widgets/app_header.dart';

void main() {
  testWidgets('AppHeader renders the expected chrome', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppHeader(title: 'Mathiz')),
      ),
    );

    expect(find.text('Mathiz'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byIcon(Icons.account_circle_outlined), findsOneWidget);
  });

  group('Screens backed by temporary history', () {
    late Directory directory;
    late Box<dynamic> box;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('mathiz_history_');
      Hive.init(directory.path);
      box = await Hive.openBox('history');
    });

    tearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });

    testWidgets('Home shows its tools and a legacy Hive entry', (tester) async {
      await tester.runAsync(() async {
        await box.add({
          'id': 'legacy-1',
          'type': 'matrix_sum',
          'category': 'matrix',
          'title': 'Soma de Matrizes',
          'description': '2x2',
          'result': '[[2, 0], [0, 2]]',
          'createdAt': '2025-01-02T00:00:00.000Z',
          'metadata': {
            'resultMatrix': [
              [2.0, 0.0],
              [0.0, 2.0],
            ],
          },
        });
        await box.close();
        box = await Hive.openBox('history');
      });

      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

      expect(find.text('Olá, Acadêmico.'), findsOneWidget);
      expect(find.text('Operações com Matrizes'), findsOneWidget);
      expect(find.text('Tabelas-Verdade'), findsOneWidget);
      expect(find.text('Soma de Matrizes'), findsOneWidget);
      expect(HistoryService.getLastActivity()?.metadata['resultMatrix'], [
        [2.0, 0.0],
        [0.0, 2.0],
      ]);
    });

    testWidgets('Logic generates and saves a table with 256 rows', (
      tester,
    ) async {
      const expression = 'A∧B∧C∧D∧E∧F∧G∧H';
      await tester.pumpWidget(const MaterialApp(home: LogicScreen()));
      await tester.enterText(find.byType(TextField), expression);
      final generateButton = find.text('Gerar Tabela');
      await tester.ensureVisible(generateButton);

      await tester.runAsync(() async {
        final saved = box.watch().first.timeout(const Duration(seconds: 10));
        await tester.tap(generateButton);
        await saved;
        await box.flush();
      });
      await tester.pumpAndSettle();

      final activity = HistoryService.getLastActivity();
      expect(activity?.description, expression);
      expect(activity?.metadata['totalRows'], 256);
      expect(activity?.metadata['truthTable'], hasLength(256));
      expect(tester.takeException(), isNull);
    });

    for (final (expression, message) in [
      ('(P∧)', 'Expressão inválida'),
      ('A∧B∧C∧D∧E∧F∧G∧H∧I', 'Limite de 8 variáveis (256 linhas).'),
    ]) {
      testWidgets('Logic rejects $expression without saving', (tester) async {
        await tester.pumpWidget(const MaterialApp(home: LogicScreen()));
        await tester.enterText(find.byType(TextField), expression);
        final generateButton = find.text('Gerar Tabela');
        await tester.ensureVisible(generateButton);
        await tester.tap(generateButton);
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(box.isEmpty, isTrue);
      });
    }
  });
}
