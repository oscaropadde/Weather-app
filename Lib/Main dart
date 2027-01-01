import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: Weather()));

class Weather extends StatefulWidget {
  const Weather({super.key});
  @override
  State<Weather> createState() => _WeatherState();
}

class _WeatherState extends State<Weather> {
  late final Future<String> report = load();

  Future<String> load() async {
    final res = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=0.3476&longitude=32.5825'
        '&current=temperature_2m&daily=precipitation_probability_max&timezone=auto'));
    final d = jsonDecode(res.body);
    final temp = d['current']['temperature_2m'];
    final rain = d['daily']['precipitation_probability_max'][0];
    return 'Kampala\nTemperature: $temp°C\nChance of rain today: $rain%';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Weather App')),
      body: Center(
        child: FutureBuilder<String>(
          future: report,
          builder: (context, s) => Text(
            s.hasError ? 'Could not load weather' : s.data ?? 'Loading...',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}
