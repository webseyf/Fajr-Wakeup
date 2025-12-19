import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerService {
  Future<DateTime?> getNextFajr(double latitude, double longitude) async {
    final myCoordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;
    
    final now = DateTime.now();
    final prayerTimes = PrayerTimes.today(myCoordinates, params);
    
    // Check if Fajr for today has explicitly passed (using current time)
    if (prayerTimes.fajr.isAfter(now)) {
      return prayerTimes.fajr;
    } else {
      // Get tomorrow's Fajr
      final tomorrow = now.add(const Duration(days: 1));
      // Using PrayerTimes(myCoordinates, DateComponents.from(tomorrow), params, utcOffset: tomorrow.timeZoneOffset);
      // Constructing for tomorrow
      final prayerTimesTomorrow = PrayerTimes(
        myCoordinates, 
        DateComponents.from(tomorrow), 
        params,
      );
      return prayerTimesTomorrow.fajr;
    }
  }

  Future<Position> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  }
}
