import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:projekuas_skycast/models/weather_theme.dart';
import 'package:projekuas_skycast/ui/animations.dart';
import 'package:projekuas_skycast/ui/weather_effect.dart';

class DetailPage extends StatefulWidget {
  final List<Map<String, dynamic>> forecastList;
  final int selectedId;
  final String location;

  const DetailPage({
    Key? key,
    required this.forecastList,
    required this.selectedId,
    required this.location,
  }) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late int selectedIndex;

  final Color primaryColor = const Color(0xff6595E8);

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.selectedId;
  }

  String getIconUrl(String icon) {
    return 'https://openweathermap.org/img/wn/${icon}@2x.png';
  }

  Widget weatherIcon(String icon, {double size = 65}) {
    return Image.network(
      getIconUrl(icon),
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.cloud, size: size, color: Colors.white);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final weather = widget.forecastList[selectedIndex];

    final date = DateTime.parse(weather['date']);
    final description = weather['description'];

    return Scaffold(
      backgroundColor: const Color(0xffF5F8FF),

      appBar: AppBar(
        backgroundColor: const Color(0xffF5F8FF),
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.location,
          style: const TextStyle(
            color: Color(0xff263B59),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xff263B59),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, d MMMM').format(date),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Weather Forecast',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: Color(0xff263B59),
              ),
            ),

            const SizedBox(height: 25),

            // Pilihan hari
            SizedBox(
              height: 135,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.forecastList.length,
                itemBuilder: (context, index) {
                  final item = widget.forecastList[index];

                  final itemDate = DateTime.parse(item['date']);

                  final selected = index == selectedIndex;

                  return FadeSlideIn(
                    index: index,
                    offset: const Offset(0.3, 0),
                    child: Pressable(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 85,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? primaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${(item['temp'] as num).round()}°',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: selected ? Colors.white : const Color(0xff263B59),
                            ),
                          ),

                          weatherIcon(item['icon'], size: 48),

                          Text(
                            DateFormat('EEE').format(itemDate),
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            // Kartu cuaca utama
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Container(
              key: ValueKey<int>(selectedIndex),
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: weatherGradient(weather['icon'].toString()),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),

              child: Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                children: [
                  // Efek cuaca (hujan, petir, salju, dan lainnya)
                  // menutupi seluruh kartu sampai ke tepinya
                  Positioned(
                    left: -22,
                    top: -22,
                    right: -22,
                    bottom: -22,
                    child: WeatherEffect(icon: weather['icon'].toString()),
                  ),

                  Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          description.toString().toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      Floating(child: weatherIcon(weather['icon'], size: 100)),
                    ],
                  ),

                  CountUp(
                      value: (weather['temp'] as num).toDouble(),
                      builder: (context, current) {
                        return Text(
                          '${current.round()}°C',
                          style: const TextStyle(
                      color: Colors.white,
                      fontSize: 65,
                      fontWeight: FontWeight.bold,
                    ),
                        );
                      },
                    ),

                  const SizedBox(height: 5),

                  Text(
                    widget.location,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
                ],
              ),
            )
            ),

            const SizedBox(height: 28),

            const Text(
              'Weather Details',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xff263B59),
              ),
            ),

            const SizedBox(height: 15),

            FadeSlideIn(
              index: 5,
              child: Row(
              children: [
                metricCard(
                  Icons.air,
                  'Wind Speed',
                  '${(weather['wind_speed'] as num).round()} km/h',
                ),

                const SizedBox(width: 10),

                metricCard(
                  Icons.water_drop_outlined,
                  'Humidity',
                  '${weather['humidity']}%',
                ),
              ],
            )
            ),

            const SizedBox(height: 12),

            FadeSlideIn(
              index: 6,
              child: Row(
              children: [
                metricCard(
                  Icons.thermostat,
                  'Max Temp',
                  '${(weather['temp_max'] as num).round()}°C',
                ),

                const SizedBox(width: 10),

                metricCard(
                  Icons.ac_unit,
                  'Min Temp',
                  '${(weather['temp_min'] as num).round()}°C',
                ),
              ],
            )
            ),

            const SizedBox(height: 30),

            const Text(
              'Daily Forecast',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xff263B59),
              ),
            ),

            const SizedBox(height: 12),

            ...List.generate(widget.forecastList.length, (index) {
              final item = widget.forecastList[index];
              final itemDate = DateTime.parse(item['date']);

              return FadeSlideIn(
                index: index + 3,
                child: Pressable(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },

                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: index == selectedIndex
                        ? const Color(0xffE5EEFF)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat('d MMMM, EEEE').format(itemDate),
                          style: const TextStyle(
                            color: Color(0xff263B59),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      weatherIcon(item['icon'], size: 45),

                      const SizedBox(width: 8),

                      Text(
                        '${(item['temp_max'] as num).round()}° / ${(item['temp_min'] as num).round()}°',
                        style: const TextStyle(
                          color: Color(0xff6595E8),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget metricCard(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: primaryColor, size: 28),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              value,
              style: const TextStyle(
                color: Color(0xff263B59),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}