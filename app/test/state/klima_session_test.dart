// Tes lapisan data dan state Phase 2: data demo konsisten, gabung, check-in,
// ringkasan kehadiran, kebiasaan harian, dan format tanggal Indonesia.

import 'package:flutter_test/flutter_test.dart';
import 'package:klima/core/format/klima_format.dart';
import 'package:klima/core/theme/theme.dart';
import 'package:klima/data/demo_data.dart';
import 'package:klima/data/models.dart';
import 'package:klima/state/klima_session.dart';

/// Kamis, 29 Oktober 2026 jam 09.41 (jam di Figma), supaya angka mirip desain.
final _now = DateTime(2026, 10, 29, 9, 41);

KlimaSession _session() => KlimaSession.demo(clock: () => _now);

void main() {
  group('data demo', () {
    test('id unik dan semua event punya slot masuk akal', () {
      final events = buildDemoEvents(_now);
      expect(events.map((e) => e.id).toSet().length, events.length);
      for (final e in events) {
        expect(e.end.isAfter(e.start), isTrue, reason: e.id);
        expect(e.slotsTaken, lessThan(e.slotsTotal), reason: e.id);
        expect(e.roles, isNotEmpty, reason: e.id);
        expect(e.attendees.length, e.slotsTaken, reason: e.id);
      }
    });

    test('event relawan punya tugas dan syarat; event biasa punya bawaan', () {
      final s = _session();
      final banjir = s.events.byId(DemoIds.banjir)!;
      expect(banjir.volunteer, isTrue);
      expect(banjir.tasks, hasLength(3));
      expect(banjir.requirements, hasLength(4));
      expect(banjir.joinLabel, 'Daftar jadi relawan');
      final mangrove = s.events.byId(DemoIds.mangrove)!;
      expect(mangrove.volunteer, isFalse);
      expect(mangrove.bring, hasLength(3));
      expect(mangrove.joinLabel, 'Gabung event');
    });

    test('tanggal relatif ke hari ini: banjir 2 hari lagi, mangrove 9', () {
      final s = _session();
      final banjir = s.events.byId(DemoIds.banjir)!;
      final mangrove = s.events.byId(DemoIds.mangrove)!;
      expect(
        KlimaFormat.startsIn(banjir.start, banjir.end, _now),
        'Mulai 2 hari lagi',
      );
      expect(
        KlimaFormat.startsIn(mangrove.start, mangrove.end, _now),
        'Mulai 9 hari lagi',
      );
      expect(KlimaFormat.isSoon(banjir.start, _now), isTrue);
      expect(KlimaFormat.isSoon(mangrove.start, _now), isFalse);
    });

    test('repository mengembalikan null untuk id tak dikenal', () {
      expect(_session().events.byId('tidak-ada'), isNull);
    });
  });

  group('akun demo', () {
    test('ringkasan kehadiran seperti Figma: 4 event, 11 jam, 3 bulan', () {
      final s = _session();
      expect(s.attendedCount, 4);
      expect(s.fieldHours, 11);
      expect(s.activeMonths, 3);
      expect(s.attendedIn(_now), hasLength(2));
    });

    test('sudah terdaftar di Relawan Tanggap Banjir', () {
      final s = _session();
      expect(s.isJoined(DemoIds.banjir), isTrue);
      expect(s.nextJoined?.id, DemoIds.banjir);
      expect(s.slotsTaken(s.events.byId(DemoIds.banjir)!), 22);
    });

    test('Untuk kamu mengikuti peran; peran lain terpisah', () {
      final s = _session();
      expect(s.forYou.map((e) => e.id), contains(DemoIds.mangrove));
      expect(s.otherRoles.map((e) => e.id), contains(DemoIds.bankSampah));
      s.role = KlimaRole.recycler;
      expect(s.forYou.map((e) => e.id), contains(DemoIds.bankSampah));
      expect(s.otherRoles.map((e) => e.id), contains(DemoIds.kebun));
      for (final e in s.upcoming) {
        expect(e.end.isAfter(_now), isTrue);
      }
    });
  });

  group('perubahan state', () {
    test('ganti peran, spirit, nama spirit memberi tahu pendengar', () {
      final s = _session();
      var calls = 0;
      s.addListener(() => calls++);
      s.role = KlimaRole.gardener;
      s.spirit = SpiritPalette.penyu;
      s.spiritName = '  Pipi ';
      expect(calls, 3);
      expect(s.spiritTitle, 'Pipi si Penyu');
      s.spiritName = '';
      expect(s.spiritTitle, 'Si Penyu');
      // Nilai sama tidak memicu gambar ulang.
      s.role = KlimaRole.gardener;
      expect(calls, 4);
    });

    test('gabung menambah slot; batal mengurangi', () {
      final s = _session();
      final e = s.events.byId(DemoIds.mangrove)!;
      expect(s.slotsTaken(e), 36);
      s.join(e.id);
      expect(s.isJoined(e.id), isTrue);
      expect(s.slotsTaken(e), 37);
      expect(s.joinedUpcoming.map((x) => x.id), [
        DemoIds.banjir,
        DemoIds.mangrove,
      ]);
      s.leave(e.id);
      expect(s.slotsTaken(e), 36);
    });

    test('event yang sudah lewat tidak bisa diikuti', () {
      final s = _session();
      s.join(DemoIds.attended.first);
      expect(s.joinedUpcoming, hasLength(1));
    });

    test('check-in hanya untuk event yang diikuti, lalu terhitung', () {
      final s = _session();
      s.checkIn(DemoIds.mangrove); // belum ikut: ditolak
      expect(s.isCheckedIn(DemoIds.mangrove), isFalse);

      s.checkIn(DemoIds.banjir);
      expect(s.isCheckedIn(DemoIds.banjir), isTrue);
      expect(s.checkInTime(DemoIds.banjir), _now);
      expect(s.attendedCount, 5);
      expect(s.nextJoined, isNull);
      // Setelah check-in tidak bisa batal.
      s.leave(DemoIds.banjir);
      expect(s.isJoined(DemoIds.banjir), isTrue);
    });

    test('kebiasaan harian dicentang per hari', () {
      final s = _session();
      expect(s.habitDone('Bawa tumbler'), isFalse);
      s.toggleHabit('Bawa tumbler');
      expect(s.habitDone('Bawa tumbler'), isTrue);
      s.toggleHabit('Bawa tumbler');
      expect(s.habitDone('Bawa tumbler'), isFalse);
    });
  });

  group('format Indonesia', () {
    final start = DateTime(2026, 11, 7, 7, 30);
    final end = DateTime(2026, 11, 7, 10, 30);

    test('tanggal dan jam seperti Figma', () {
      expect(KlimaFormat.eventWhen(start, end), 'Sab, 7 Nov · 07.30–10.30');
      expect(KlimaFormat.bannerDate(DateTime(2026, 10, 31)), 'SAB, 31 OKT');
      expect(KlimaFormat.monthYear(DateTime(2026, 10)), 'Oktober 2026');
      expect(KlimaFormat.monthYearCaps(DateTime(2026, 10)), 'OKT 2026');
    });

    test('hitung mundur', () {
      final now = DateTime(2026, 11, 6, 20);
      expect(KlimaFormat.startsIn(start, end, now), 'Mulai besok');
      expect(
        KlimaFormat.startsIn(start, end, DateTime(2026, 11, 7, 6)),
        'Hari ini',
      );
      expect(
        KlimaFormat.startsIn(start, end, DateTime(2026, 11, 7, 8)),
        'Sedang berlangsung',
      );
      expect(
        KlimaFormat.startsIn(start, end, DateTime(2026, 11, 8)),
        'Selesai',
      );
    });
  });
}
