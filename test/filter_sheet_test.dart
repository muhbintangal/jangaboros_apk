import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jangaboros_apk/data/models/kategori.dart';
import 'package:jangaboros_apk/features/riwayat/filter_sheet.dart';

void main() {
  testWidgets('applies the selected category after filter confirmation', (
    tester,
  ) async {
    HistoryFilter? appliedFilter;
    const category = Kategori(
      id: 7,
      nama: 'Makanan',
      jenis: 'pengeluaran',
      ikon: 'restaurant',
      warna: 'orange',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                appliedFilter = await showModalBottomSheet<HistoryFilter>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const FilterSheet(
                    categories: [category],
                    initial: HistoryFilter(),
                  ),
                );
              },
              child: const Text('Buka filter'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Makanan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    expect(appliedFilter?.kategoriId, 7);
    expect(appliedFilter?.bulan, isNull);
  });
}
