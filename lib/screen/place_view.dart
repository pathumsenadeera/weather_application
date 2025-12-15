import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:weather_app/models/current_weather.dart';
import 'package:weather_app/models/prediction_model.dart';
import 'package:weather_app/services/weather_services.dart';
import 'package:weather_app/models/hourly_weather.dart';

class PlaceView extends StatefulWidget {
  final PredictionModel prediction;
  const PlaceView({super.key, required this.prediction});

  @override
  State<PlaceView> createState() => _PlaceViewState();
}

class _PlaceViewState extends State<PlaceView> {
  late Future<CurrentWeather?> getCurrentWeather;
  late Future<List<HourlyWeather>> hourlyWeatherList;
  @override
  void initState() {
    super.initState();
    getCurrentWeather = WeatherServices().getCurrentWeather(
      widget.prediction.name,
    );
    hourlyWeatherList = WeatherServices().getHourlyWeather(
      widget.prediction.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.lightBlue.shade50),

              child: Stack(
                children: [
                  //SizedBox(height: 60),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: LottieBuilder.asset('assets/lotties/bg2.json'),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: BackButton(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: FutureBuilder(
                      future: getCurrentWeather,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return SizedBox(
                            height: 200,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (snapshot.hasError || snapshot.data == null) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Text('Something went wrong....'),
                            ),
                          );
                        }
                        CurrentWeather currentWeather = snapshot.data!;
                        return SizedBox(
                          height: 200,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${currentWeather.temp}°C',
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueAccent.shade700,
                                      ),
                                    ),
                                    Image.network(
                                      currentWeather.condition.icon,
                                      width: 50,
                                    ),
                                  ],
                                ),
                                Text(
                                  currentWeather.condition.text,
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                Text(
                                  widget.prediction.name,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 30,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    'Hourly Weather Forecast',
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
            FutureBuilder(
              future: hourlyWeatherList,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey.shade400,
                    highlightColor: Colors.grey,
                    child: ListView.builder(
                      itemCount: 10,
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Text("Somthing went wrong");
                }
                final list =
                    snapshot.data!
                        .where(
                          (element) => element.time.hour > DateTime.now().hour,
                        )
                        .toList();
                return MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,

                  child: ListView.builder(
                    //in coloum when we use listview.builer
                    shrinkWrap: true,
                    itemCount: list.length,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey.shade100,
                          radius: 25,
                          child: Image.network(
                            list[index].condition.icon,

                            height: 35,
                          ),
                        ),
                        trailing: Text(
                          '${list[index].temp}°C',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: Colors.blue,
                          ),
                        ),
                        title: Text(
                          list[index].condition.text,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        subtitle: Text(
                          DateFormat('hh.mm.a').format(list[index].time),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
