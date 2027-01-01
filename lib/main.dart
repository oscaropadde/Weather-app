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
  late Future<String> report = load('Kampala');

  Future<String> load(String town) async {
    final found = await http.get(Uri.https('geocoding-api.open-meteo.com',
        '/v1/search', {'name': town, 'count': '1'}));
    final places = jsonDecode(found.body)['results'];
    if (places == null) return 'Town not found';
    final p = places[0];

    final res = await http.get(Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${p['latitude']}',
      'longitude': '${p['longitude']}',
      'current': 'temperature_2m',
      'daily': 'precipitation_probability_max',
      'timezone': 'auto',
    }));
    final d = jsonDecode(res.body);
    final temp = d['current']['temperature_2m'];
    final rain = d['daily']['precipitation_probability_max'][0];
    return '${p['name']}, ${p['country']}\n'
        'Temperature: $temp°C\nChance of rain today: $rain%';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Weather App')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Type a town and press Enter',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (town) {
                setState(() {
                  report = load(town.trim());
                });
              },
            ),
            const SizedBox(height: 40),
            FutureBuilder<String>(
              future: report,
              builder: (context, s) => Text(
                s.connectionState != ConnectionState.done
                    ? 'Loading...'
                    : s.hasError
                        ? 'Could not load weather'
                        : s.data!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
