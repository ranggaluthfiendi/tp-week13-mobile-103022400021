import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/user_controller.dart';

void main() {
  testWidgets('Tambah user, validasi, dan baca real-time', (tester) async {
    final db = FakeFirebaseFirestore();
    final controller = UserController(firestore: db);
    await tester.pumpWidget(
      MaterialApp(home: HomePage(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada data'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah user'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), ' Rangga ');
    await tester.enterText(find.byType(TextFormField).at(1), ' Mahasiswa ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah User Baru'), findsNothing);
    expect(find.text('Rangga'), findsOneWidget);
    final data = (await controller.StreamUsers().first).docs.single.data();
    expect(data['name'], 'Rangga');
    expect(data['description'], 'Mahasiswa');
    expect(data['createdAt'], isNotNull);
    expect(tester.takeException(), isNull);
  });
}
