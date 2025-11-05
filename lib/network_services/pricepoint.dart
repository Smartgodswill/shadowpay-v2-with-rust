
class PricePoint {
  final DateTime time;
  final double price;

  PricePoint({
    required this.time,
    required this.price,
  });
}


Future<List<PricePoint>> fetchBitcoinPricePoints() async {
  await Future.delayed(const Duration(seconds: 2)); 
  return List.generate(
    20,
    (index) => PricePoint(
      time: DateTime.now().subtract(Duration(minutes: 20 - index)),
      price: 68000 + (index * 5).toDouble(),
    ),
  );
}
