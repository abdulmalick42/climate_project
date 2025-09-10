import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const apiKey = 'a502a2e7bb1217adaa96c010bebd8ae7';
const openWeatherMapURL = 'https://api.openweathermap.org/data/2.5/weather';

class WeatherModel {
  // Get weather by city name
  Future<dynamic> getCityWeather(String cityName) async {
    try {
      var url = '$openWeatherMapURL?q=$cityName&appid=$apiKey&units=metric';
      http.Response response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Error fetching city weather: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in getCityWeather: $e');
      return null;
    }
  }

  // Get weather by current location
  Future<dynamic> getLocationAndWeather() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permission denied.');
          return null;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        print('Location permission permanently denied.');
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      double latitude = position.latitude;
      double longitude = position.longitude;

      var url =
          '$openWeatherMapURL?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric';
      http.Response response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Error fetching weather: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in getLocationAndWeather: $e');
      return null;
    }
  }

  String getWeatherIcon(int condition) {
    if (condition < 300) return '🌩';
    else if (condition < 400) return '🌧';
    else if (condition < 600) return '☔️';
    else if (condition < 700) return '☃️';
    else if (condition < 800) return '🌫';
    else if (condition == 800) return '☀️';
    else if (condition <= 804) return '☁️';
    else return '🤷‍';
  }

  String getMessage(int temp) {
    if (temp > 25) return 'It’s 🍦 time';
    else if (temp > 20) return 'Time for shorts and 👕';
    else if (temp < 10) return 'You’ll need 🧣 and 🧤';
    else return 'Bring a 🧥 just in case';
  }
}
