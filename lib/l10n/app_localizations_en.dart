// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OjekKit';

  @override
  String get whereToToday => 'Where to today?';

  @override
  String get searchDestination => 'Where to?';

  @override
  String get whenNow => 'Now';

  @override
  String get whenLater => 'Later';

  @override
  String get heroHeadline => 'Ride Fast,';

  @override
  String get heroSubline => 'Go Open.';

  @override
  String get chooseRideTitle => 'Choose your ride';

  @override
  String get selectDestinationHint => 'Pick a destination first';

  @override
  String fromFare(String fare) {
    return 'From $fare';
  }

  @override
  String get currentLocation => 'Current Location';

  @override
  String get setPickupHint => 'Set pickup location';

  @override
  String get destination => 'Destination';

  @override
  String get pickup => 'Pickup';

  @override
  String get motorbike => 'Motorbike';

  @override
  String get motorbikeMeta => '2 min · 1 passenger';

  @override
  String get car => 'Car';

  @override
  String get carMeta => '4 min · Up to 4 seats';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String scheduleMeta(String when) {
    return 'Pickup: $when';
  }

  @override
  String swipeToBook(String fare) {
    return 'Pesan · $fare';
  }

  @override
  String confirmVehicle(String vehicle) {
    return 'Confirm $vehicle';
  }

  @override
  String requestVehicle(String vehicle, String fare) {
    return 'Request $vehicle · $fare';
  }

  @override
  String mockRequestSent(String vehicle, String destination) {
    return '$vehicle requested to $destination.';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navActivity => 'Activity';

  @override
  String get navAccount => 'Account';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityEmptyTitle => 'No recent trips';

  @override
  String get activityEmptyDesc =>
      'Your completed motorbike and car rides will appear here.';

  @override
  String get accountTitle => 'Account';

  @override
  String get appearanceLabel => 'Dark Appearance';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';
}
