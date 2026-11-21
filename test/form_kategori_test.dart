import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/features/kategori/form_kategori_sheet.dart';

void main() {
  testWidgets('shows an error when category name exceeds 20 characters', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FormKategoriSheet())),
    );

    await tester.enterText(find.byType(TextFormField), 'A' * 21);
    await tester.pump();

    final editableText = tester.widget<EditableText>(find.byType(EditableText));
    expect(editableText.controller.text, 'A' * 21);
    expect(find.text('Maksimal 20 karakter'), findsOneWidget);
  });
}
