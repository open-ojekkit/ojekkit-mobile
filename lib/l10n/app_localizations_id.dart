// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'OjekKit';

  @override
  String get whereToToday => 'Mau ke mana hari ini?';

  @override
  String get searchDestination => 'Mau ke mana?';

  @override
  String get whenNow => 'Sekarang';

  @override
  String get whenLater => 'Nanti';

  @override
  String get heroHeadline => 'Jalan Cepat,';

  @override
  String get heroSubline => 'Terbuka.';

  @override
  String get chooseRideTitle => 'Pilih kendaraan';

  @override
  String get selectDestinationHint => 'Pilih tujuan terlebih dahulu';

  @override
  String fromFare(String fare) {
    return 'Mulai $fare';
  }

  @override
  String get currentLocation => 'Lokasi Saat Ini';

  @override
  String get setPickupHint => 'Atur titik jemput';

  @override
  String get destination => 'Tujuan';

  @override
  String get pickup => 'Jemput';

  @override
  String get motorbike => 'Motor';

  @override
  String get motorbikeMeta => '2 mnt · 1 penumpang';

  @override
  String get car => 'Mobil';

  @override
  String get carMeta => '4 mnt · Maks. 4 kursi';

  @override
  String get scheduleTitle => 'Jadwal';

  @override
  String scheduleMeta(String when) {
    return 'Jemput: $when';
  }

  @override
  String get swipeToBook => 'Pesan';

  @override
  String confirmVehicle(String vehicle) {
    return 'Konfirmasi $vehicle';
  }

  @override
  String requestVehicle(String vehicle, String fare) {
    return 'Pesan $vehicle · $fare';
  }

  @override
  String mockRequestSent(String vehicle, String destination) {
    return 'Pesanan $vehicle ke $destination dikirim.';
  }

  @override
  String get navHome => 'Beranda';

  @override
  String get navActivity => 'Aktivitas';

  @override
  String get navAccount => 'Saya';

  @override
  String get activityTitle => 'Aktivitas';

  @override
  String get activityEmptyTitle => 'Belum ada perjalanan';

  @override
  String get activityEmptyDesc =>
      'Riwayat perjalanan motor dan mobil Anda akan tampil di sini.';

  @override
  String get accountTitle => 'Saya';

  @override
  String get sectionAccount => 'Akun';

  @override
  String get sectionPreferences => 'Preferensi';

  @override
  String get sectionSupport => 'Bantuan';

  @override
  String get manageProfile => 'Kelola Profil';

  @override
  String get securityPrivacy => 'Keamanan & Privasi';

  @override
  String get notificationsLabel => 'Notifikasi';

  @override
  String get appearanceLabel => 'Mode Gelap';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get helpCenter => 'Pusat Bantuan';

  @override
  String get termsPolicies => 'Syarat & Kebijakan';

  @override
  String get aboutUs => 'Tentang Kami';
}
