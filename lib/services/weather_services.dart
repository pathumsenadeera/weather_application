import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:weather_app/models/astro_model.dart';
import 'package:weather_app/models/current_weather.dart';
import 'package:weather_app/models/hourly_weather.dart';
import 'package:weather_app/models/prediction_model.dart';

class WeatherServices {
  String apiKey = 'key=914283b5611549579c6123739252008';
  Future<CurrentWeather?> getCurrentWeather(String query) async {
    final endPoint =
        'http://api.weatherapi.com/v1/current.json?$apiKey&q=$query';

    final response = await http.get(
      Uri.parse(endPoint),
    ); //convert string as url link

    if (response.statusCode == 200) {
      Map<String, dynamic> body = jsonDecode(
        response.body,
      ); //convert strin to json / map
      CurrentWeather currentWeather = CurrentWeather.fromjson(body);
      Logger().f(currentWeather.name);
      return currentWeather;
    } else {
      Logger().e(response.statusCode);
      return null;
    }
  }

  //Future<void> getAutoCompleateResult(String text) async {
  Future<List<PredictionModel>> getAutoCompleateResult(String text) async {
    final endpoint = 'http://api.weatherapi.com/v1/search.json?$apiKey&q=$text';

    final response = await http.get(Uri.parse(endpoint));

    if (response.statusCode == 200) {
      List<dynamic> result = jsonDecode(response.body);
      Logger().e(result);
      List<PredictionModel> prediction =
          result.map((e) => PredictionModel.fromJson(e)).toList();
      return prediction;
    } else {
      Logger().e(response.statusCode);
      return [];
    }
  }

  //Future<void> getHourlyWeather(String query) async
  Future<List<HourlyWeather>> getHourlyWeather(String query) async {
    final endpoint =
        'http://api.weatherapi.com/v1/forecast.json?$apiKey&q=$query&days=1&aqi=no&alerts=no';

    //for error handle use try catch, if try one is fail, bring and come the error to catch
    try {
      final response = await http.get(Uri.parse(endpoint));
      if (response.statusCode == 200) {
        //string to map (jsonDecode)
        Map<String, dynamic> body = jsonDecode(response.body);
        List<dynamic> hourlyData = body['forecast']['forecastday'][0]['hour'];
        List<HourlyWeather> hourlyWeatherList =
            hourlyData.map((e) => HourlyWeather.fromJson(e)).toList();
        Logger().e(hourlyWeatherList.length);
        return hourlyWeatherList;
      } else {
        Logger().e(response.statusCode);
        return [];
      }
    } catch (e) {
      Logger().e(e);
      return [];
    }
  }

  //AstroModel? - can come as return astro value or null value
  Future<AstroModel?> getAstronomyData(String query) async {
    final endpoint =
        'http://api.weatherapi.com/v1/astronomy.json?$apiKey&q=$query';

    //request to api
    //can't be use derectly endpoint as URL becouse it has multiple valus therefor use uri object
    //.parse can be convert string value related data type
    final response = await http.get(Uri.parse(endpoint));
    if (response.statusCode == 200) {
      //ecode use to convert String to map
      Map<String, dynamic> body = jsonDecode(response.body);
      final astroModel = AstroModel.fromJson(body['astronomy']['astro']);
      return astroModel;
    } else {
      Logger().e(response.statusCode);
      return null;
    }
  }
}
