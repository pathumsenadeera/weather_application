import 'package:weather_app/models/condition_model.dart';

class CurrentWeather {
  String name;
  double temp;
  Condition condition;

  CurrentWeather({
    required this.name,
    required this.condition,
    required this.temp,
  });
  //Additional constractor like image.asset() to get map details
  factory CurrentWeather.fromjson(Map<String, dynamic> json) {
    return CurrentWeather(
      name: json['location']['name'],
      condition: Condition.fromjason(json['current']['condition']),
      temp: json['current']['temp_c'],
    );
  }
}

//fromjson
