import 'package:flutter/material.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/getstartedscreen.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {

  @override
  void initState() {
    super.initState();

    // Navigate after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SelectWalletScreen()
        ),
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kblackcolor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Center(child: ratelLoadingIndicator(color: kBtcColor))],
      ),
    );
  }
}
