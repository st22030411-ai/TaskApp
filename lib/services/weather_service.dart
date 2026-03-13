import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  Future getWeather() async {
    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?q=Mexico&appid=7e162a4a66a8fa9950d66129e7bcd997&units=metric",
    );

    var response = await http.get(url);

    var data = jsonDecode(response.body);

    return {
      "temp": data["main"]["temp"],
      "city": data["name"],
      "icon": data["weather"][0]["icon"],
    };
  }
}
