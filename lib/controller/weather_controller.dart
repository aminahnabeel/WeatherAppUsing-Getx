import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class WeatherController extends GetxController {

  var isLoading = false.obs;
  var city = ''.obs;
  var temperature = 0.0.obs;

  Future<void> getWeather(String cityName) async {

    if (cityName.isEmpty) {
      Get.snackbar("Error", "Enter city name");
      return;
    }

    isLoading.value = true;

    try {

      // Get city coordinates
      final geoResponse = await http.get(
        Uri.parse(
          "https://geocoding-api.open-meteo.com/v1/search?name=$cityName&count=1",
        ),
      );

      final geoData = jsonDecode(geoResponse.body);

      final latitude = geoData["results"][0]["latitude"];
      final longitude = geoData["results"][0]["longitude"];

      // Get weather
      final weatherResponse = await http.get(
        Uri.parse(
          "https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=temperature_2m",
        ),
      );

      final weatherData = jsonDecode(weatherResponse.body);

      city.value = cityName;
      temperature.value =
          weatherData["current"]["temperature_2m"].toDouble();

      Get.toNamed("/weather-detail");

    } catch (e) {

      Get.snackbar("Error", "City not found");

    } finally {

      isLoading.value = false;

    }
  }
}