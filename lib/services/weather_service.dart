import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  // Note: In a real app, you would use a proper weather API like OpenWeatherMap
  // For this demo, we'll use a mock service
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _apiKey = 'your_api_key_here'; // Replace with actual API key

  Future<WeatherInfo> getWeatherForLocation(String location) async {
    try {
      // TODO: Implement actual weather API call
      // For now, return mock weather data
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      
      return _getMockWeatherData(location);
    } catch (e) {
      throw Exception('Failed to fetch weather data: $e');
    }
  }

  Future<WeatherInfo> getWeatherForCoordinates(double lat, double lon) async {
    try {
      // TODO: Implement actual weather API call with coordinates
      await Future.delayed(const Duration(seconds: 1));
      
      return _getMockWeatherData('Location at $lat, $lon');
    } catch (e) {
      throw Exception('Failed to fetch weather data: $e');
    }
  }

  WeatherInfo _getMockWeatherData(String location) {
    // Mock weather data - in a real app, this would come from an API
    final mockWeatherData = {
      'tokyo': WeatherInfo(
        location: 'Tokyo, Japan',
        temperature: 22,
        condition: 'Partly Cloudy',
        humidity: 65,
        windSpeed: 12,
        description: 'Perfect weather for sightseeing',
        icon: 'partly_cloudy',
      ),
      'paris': WeatherInfo(
        location: 'Paris, France',
        temperature: 18,
        condition: 'Sunny',
        humidity: 55,
        windSpeed: 8,
        description: 'Great weather for outdoor activities',
        icon: 'sunny',
      ),
      'london': WeatherInfo(
        location: 'London, UK',
        temperature: 15,
        condition: 'Rainy',
        humidity: 80,
        windSpeed: 15,
        description: 'Don\'t forget your umbrella!',
        icon: 'rainy',
      ),
      'new york': WeatherInfo(
        location: 'New York, USA',
        temperature: 25,
        condition: 'Clear',
        humidity: 60,
        windSpeed: 10,
        description: 'Beautiful clear skies',
        icon: 'clear',
      ),
    };

    final locationKey = location.toLowerCase();
    return mockWeatherData[locationKey] ?? WeatherInfo(
      location: location,
      temperature: 20,
      condition: 'Unknown',
      humidity: 50,
      windSpeed: 10,
      description: 'Weather information not available',
      icon: 'unknown',
    );
  }

  String getWeatherDescription(WeatherInfo weather) {
    final temp = weather.temperature;
    final condition = weather.condition.toLowerCase();
    
    if (temp > 30) {
      return 'Hot weather - pack light, breathable clothing and sunscreen';
    } else if (temp > 20) {
      return 'Warm weather - comfortable for outdoor activities';
    } else if (temp > 10) {
      return 'Cool weather - bring layers and a light jacket';
    } else {
      return 'Cold weather - pack warm clothing and winter accessories';
    }
  }

  List<String> getWeatherRecommendations(WeatherInfo weather) {
    final recommendations = <String>[];
    
    if (weather.condition.toLowerCase().contains('rain')) {
      recommendations.add('Pack rain gear and waterproof items');
    }
    
    if (weather.temperature > 25) {
      recommendations.add('Bring sunscreen and sun protection');
    }
    
    if (weather.temperature < 10) {
      recommendations.add('Pack warm layers and winter accessories');
    }
    
    if (weather.windSpeed > 15) {
      recommendations.add('Consider wind-resistant clothing');
    }
    
    if (weather.humidity > 70) {
      recommendations.add('Pack moisture-wicking clothing');
    }
    
    return recommendations;
  }
}

class WeatherInfo {
  final String location;
  final double temperature;
  final String condition;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;

  WeatherInfo({
    required this.location,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
  });

  Map<String, dynamic> toJson() {
    return {
      'location': location,
      'temperature': temperature,
      'condition': condition,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'description': description,
      'icon': icon,
    };
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      location: json['location'],
      temperature: json['temperature'].toDouble(),
      condition: json['condition'],
      humidity: json['humidity'],
      windSpeed: json['windSpeed'].toDouble(),
      description: json['description'],
      icon: json['icon'],
    );
  }
}
