import 'package:flutter/material.dart';
import '../theme.dart';

// Create type-safe models for your weather data
class DailyWeather {
  final String day;
  final IconData icon;
  final String temp;

  DailyWeather({required this.day, required this.icon, required this.temp});
}

class HourlyWeather {
  final String time;
  final IconData icon;
  final String temp;

  HourlyWeather({required this.time, required this.icon, required this.temp});
}

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dailyWeather = [
      DailyWeather(day: "Today", icon: Icons.wb_sunny, temp: "17°"),
      DailyWeather(day: "Tomorrow", icon: Icons.cloud, temp: "10°/3°"),
      DailyWeather(day: "Tue, Oct 29", icon: Icons.ac_unit, temp: "5°/-5°"),
      DailyWeather(day: "Wed, Oct 30", icon: Icons.cloud, temp: "7°/-3°"),
      DailyWeather(day: "Thu, Oct 31", icon: Icons.grain, temp: "1°/-10°"),
      DailyWeather(day: "Fri, Nov 1", icon: Icons.wb_cloudy, temp: "3°/-7°"),
      DailyWeather(day: "Sat, Nov 2", icon: Icons.wb_sunny, temp: "2°/-7°"),
    ];

    final hourlyWeather = [
      HourlyWeather(time: "Now", icon: Icons.wb_sunny, temp: "17°"),
      HourlyWeather(time: "1:00pm", icon: Icons.wb_sunny, temp: "17°"),
      HourlyWeather(time: "2:00pm", icon: Icons.wb_sunny, temp: "16°"),
      HourlyWeather(time: "3:00pm", icon: Icons.wb_sunny, temp: "16°"),
      HourlyWeather(time: "4:00pm", icon: Icons.wb_sunny, temp: "15°"),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Weather",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              // Daily Weather
              Expanded(
                child: ListView.separated(
                  itemCount: dailyWeather.length,
                  separatorBuilder:
                      (_, __) => Divider(color: Colors.grey.shade300),
                  itemBuilder: (context, index) {
                    final item = dailyWeather[index];
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.day,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(item.icon, color: Colors.purple, size: 28),
                            const SizedBox(width: 12),
                            Text(
                              item.temp,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 16),
              // Hourly Weather
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: hourlyWeather.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final item = hourlyWeather[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.time,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Icon(item.icon, color: Colors.purple, size: 28),
                        const SizedBox(height: 8),
                        Text(
                          item.temp,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
