import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/controllers/user_controller.dart';
import 'package:flutter_application_1/pages/users_page.dart';
import 'package:flutter_application_1/widgets/add_user_sheet.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('TestRoboto')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('test/fonts/roboto-regular.ttf').readAsBytes(),
          ),
        ),
      );
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('test/fonts/materialicons-regular.otf').readAsBytes(),
          ),
        ),
      );
    await icons.load();
  });
  test('create menyimpan field dan stream membaca user baru', () async {
    final db = FakeFirebaseFirestore();
    final controller = UserController(firestore: db);
    expect((await controller.StreamUsers().first).docs, isEmpty);
    await controller.createUsers(' Rangga ', ' Mahasiswa ');
    final docs = (await controller.StreamUsers().first).docs;
    expect(docs.single.data()['name'], 'Rangga');
    expect(docs.single.data()['description'], 'Mahasiswa');
    expect(docs.single.data()['createdAt'], isNotNull);
  });

  testWidgets('UI kosong, kartu real-time, dan form menyimpan', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MainApp());
    expect(find.text('Hubungkan Firebase dulu'), findsOneWidget);
    final baseTheme = Theme.of(
      tester.element(find.text('Hubungkan Firebase dulu')),
    );
    final theme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(fontFamily: 'TestRoboto'),
      appBarTheme: baseTheme.appBarTheme.copyWith(
        titleTextStyle: baseTheme.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: 'TestRoboto',
        ),
      ),
    );
    final db = FakeFirebaseFirestore();
    final controller = UserController(firestore: db);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: RepaintBoundary(
          key: const Key('screen'),
          child: UsersPage(usersStream: controller.StreamUsers()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada data'), findsOneWidget);
    await expectLater(
      find.byKey(const Key('screen')),
      matchesGoldenFile('previews/empty.png'),
    );
    await controller.createUsers(
      'Rangga Luthfiendi',
      'Mahasiswa Telkom University',
    );
    await tester.pumpAndSettle();
    expect(find.text('Rangga Luthfiendi'), findsOneWidget);
    await expectLater(
      find.byKey(const Key('screen')),
      matchesGoldenFile('previews/users.png'),
    );
    await tester.tap(find.byTooltip('Tambah user'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah User Baru'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    // Form terpisah memakai Firestore tiruan agar tidak membutuhkan akun Firebase.
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: RepaintBoundary(
            key: const Key('form'),
            child: Material(
              color: Colors.white,
              child: AddUserSheet(controller: controller),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Name 1');
    await tester.enterText(find.byType(TextFormField).at(1), 'Desc 1');
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const Key('form')),
      matchesGoldenFile('previews/form.png'),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(
      (await db.collection('users').where('name', isEqualTo: 'Name 1').get())
          .docs
          .length,
      1,
    );
    expect(tester.takeException(), isNull);
  });
}
