import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:ratel_wallet/network_services/pricepoint.dart';

/// Service class for fetching Bitcoin price data from CoinGecko.
class CoinGeckoService {
  /// Fetch Bitcoin price history (past 24 hours) from CoinGecko.
  /// [minutes] determines how many recent points to keep (default = last 60).
  static Future<List<PricePoint>> fetchBitcoinPrices({int minutes = 60}) async {
    try {
      final url = Uri.parse(
        "https://api.coingecko.com/api/v3/coins/bitcoin/market_chart?vs_currency=usd&days=1",
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch Bitcoin prices: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final List prices = data['prices'];

      // Keep only recent [minutes] data points
      final recentPrices = prices.length > minutes
          ? prices.sublist(prices.length - minutes)
          : prices;

      // Convert to list of PricePoint objects
      return recentPrices.map<PricePoint>((point) {
        return PricePoint(
          time: DateTime.fromMillisecondsSinceEpoch(point[0]),
          price: (point[1] as num).toDouble(),
        );
      }).toList();
    } catch (e) {
      print('Error fetching Bitcoin prices: $e');
      return [];
    }
  }

  /// Fetch the current live Bitcoin price (USD).
  static Future<double?> fetchCurrentBitcoinPrice() async {
    try {
      final url = Uri.parse(
        "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=usd",
      );

      final response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch current Bitcoin price');
      }

      final data = jsonDecode(response.body);
      return (data['bitcoin']['usd'] as num).toDouble();
    } catch (e) {
      print('Error fetching current Bitcoin price: $e');
      return null;
    }
  }
}
