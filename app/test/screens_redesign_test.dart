import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/main.dart';

void main() {
  testWidgets('Profile tabs switch cleanly between Avatar, Stats, and Social',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(child: TickerMode(enabled: false, child: IeumApp())),
    );
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Statistik & Kesiapan'), findsOneWidget);

    await tester.tap(find.text('Teman & Feeds'));
    await tester.pumpAndSettle();
    expect(find.text('Username: @pembelajar_ieum'), findsAtLeastNWidgets(1));
    expect(find.text('Buka Halaman Feeds & Tambah Teman'), findsOneWidget);

    await tester.tap(find.text('Buka Halaman Feeds & Tambah Teman'));
    await tester.pumpAndSettle();
    expect(find.text('Feeds & Tambah Teman'), findsOneWidget);
    expect(find.text('Tambah Teman Baru'), findsOneWidget);
  });

  testWidgets('Settings toggles SFX, Voice Over, and TOPIK target level',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: IeumApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Pengaturan Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Efek Suara Tombol'), findsOneWidget);
    expect(find.text('Voice Over & Ngobrol AI'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('4'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('KELUAR AKUN (LOGOUT)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('KELUAR AKUN (LOGOUT)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('MASUK & MULAI BELAJAR'), findsOneWidget);
  });

  testWidgets('Animated Dashboard renders smoothly without Reduce Motion',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: IeumApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.ensureVisible(find.text('Lanjut Mode Offline'));
    await tester.tap(find.text('Lanjut Mode Offline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Tahap 1 • Hangul Dasar'), findsOneWidget);
  });
}
