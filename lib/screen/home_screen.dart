import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:weather_app/models/astro_model.dart';
import 'package:weather_app/models/current_weather.dart';
import 'package:weather_app/models/hourly_weather.dart';
import 'package:weather_app/models/prediction_model.dart';
import 'package:weather_app/screen/place_view.dart';
import 'package:weather_app/services/weather_services.dart';

class HomeScreen extends StatefulWidget {
  final CurrentWeather currentWeather;
  const HomeScreen({super.key, required this.currentWeather});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<HourlyWeather>> hourlyWeatherList;
  late Future<AstroModel?> astroModel;

  TextEditingController queryController = TextEditingController();
  List<PredictionModel> prediction = [];

  @override
  void initState() {
    super.initState();
    hourlyWeatherList = WeatherServices().getHourlyWeather(
      widget.currentWeather.name,
    );

    astroModel = WeatherServices().getAstronomyData(widget.currentWeather.name);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 400,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 370,
                    decoration: BoxDecoration(color: Colors.grey.shade600),
                    child: Stack(
                      children: [
                        LottieBuilder.asset(
                          'assets/lotties/Rainy_Night.json',
                          width: double.infinity,
                          fit: BoxFit.fill,
                        ),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.currentWeather.name,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.currentWeather.condition.text,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 8,
                                        right: 8,
                                      ),
                                      child: Text(
                                        '${widget.currentWeather.temp}°C',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Image.network(
                                      widget.currentWeather.condition.icon,
                                      width: 30,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.black54,
                            child: Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                            ),
                          ),

                          Text(
                            "Weather App",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              WeatherServices().getCurrentWeather('colombo');
                            },
                            child: CircleAvatar(
                              backgroundImage: AssetImage(
                                'assets/image/profile.jpg',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Card(
                        color: Colors.white,
                        child: Container(
                          padding: EdgeInsets.all(15),
                          width: double.infinity,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            //border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: size.width * 0.65,
                                child: TextField(
                                  controller: queryController,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Search here',
                                  ),
                                  cursorColor: Colors.grey.shade500,
                                  onChanged: (value) async {
                                    if (value.isNotEmpty) {
                                      prediction = await WeatherServices()
                                          .getAutoCompleateResult(value);
                                    } else {
                                      prediction.clear();
                                    }
                                    setState(() {});
                                  },
                                ),
                              ),
                              Icon(
                                Icons.search,
                                color: Colors.grey.shade600,
                                size: 25,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (prediction.isNotEmpty && queryController.text.isNotEmpty)
              MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: prediction.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(prediction[index].name),
                      subtitle: Text(prediction[index].country),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    PlaceView(prediction: prediction[index]),
                          ),
                        );
                        setState(() {
                          queryController.clear();
                        });
                      },
                    );
                  },
                ),
              ),

            //SizedBox(height: 10),
            LottieBuilder.asset('assets/lotties/Sunset.json'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FutureBuilder(
                future: astroModel,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade700,
                              highlightColor: Colors.grey.shade200,
                              child: Container(
                                width: 100,
                                height: 20,
                                color: Colors.grey,
                              ),
                            ),
                            Text('Sunset'),
                          ],
                        ),
                        Column(
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade700,
                              highlightColor: Colors.grey.shade200,
                              child: Container(
                                width: 100,
                                height: 20,
                                color: Colors.grey,
                              ),
                            ),
                            Text('Sunrise'),
                          ],
                        ),
                      ],
                    );
                  }
                  if (snapshot.hasError || snapshot.data == null) {
                    return Text('Something went wrong');
                  }
                  final astroModel = snapshot.data!;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            astroModel.sunset,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          Text('Sunset'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            astroModel.sunrise,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          Text('Sunrise'),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: 10),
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
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(5, (index) {
                        return Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Shimmer.fromColors(
                            //loding animation
                            baseColor: Colors.grey,
                            highlightColor: Colors.grey.shade200,
                            child: Container(
                              width: 100,
                              height: 136,
                              decoration: BoxDecoration(color: Colors.grey),
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }
                if (snapshot.hasError || snapshot.data == null) {
                  return Text('Somthing went worng');
                }
                if (snapshot.data!.isEmpty) {
                  return Text('No Data');
                }
                List<HourlyWeather> hourlyWeather =
                    snapshot.data!
                        .where(
                          (element) =>
                              element.time.hour >
                              DateTime.now()
                                  .hour, //from current time to upper times take
                        )
                        .toList();
                return SizedBox(
                  height: 136,
                  child: ListView.builder(
                    itemCount: hourlyWeather.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(6),
                        child: SizedBox(
                          width: 100,
                          height: 120,
                          child: Card(
                            color: Colors.white,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                Text(
                                  DateFormat(
                                    'h.mm a',
                                  ).format(hourlyWeather[index].time),
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: Image.network(
                                    hourlyWeather[index].condition.icon,
                                    width: 50,
                                  ),
                                ),
                                Text(
                                  '${hourlyWeather[index].temp} °C',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
