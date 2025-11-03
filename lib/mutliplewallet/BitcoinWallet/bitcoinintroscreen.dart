import 'package:flutter/material.dart';

class Bitcoinintroscreen extends StatefulWidget {
  const Bitcoinintroscreen({super.key});

  @override
  State<Bitcoinintroscreen> createState() => _BitcoinintroscreenState();
}

class _BitcoinintroscreenState extends State<Bitcoinintroscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Bitcoin Intro Screen'),
      ),
    );
  }
}