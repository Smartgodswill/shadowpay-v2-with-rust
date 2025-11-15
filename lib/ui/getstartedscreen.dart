import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/differentwalletscreen.dart';

class SelectWalletScreen extends StatefulWidget {
  const SelectWalletScreen({super.key});

  @override
  State<SelectWalletScreen> createState() => _SelectWalletScreenState();
}

class _SelectWalletScreenState extends State<SelectWalletScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  String _displayText = '';
  final String _fullText = ""; //'Cargo Pay';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
    _startTyping();
  }

  void _startTyping() {
    int index = 0;
    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (index < _fullText.length) {
        setState(() {
          _displayText += _fullText[index];
          index++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kblackcolor,
      body: Column(
        children: [
          AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: kblackcolor,
          ),
          const SizedBox(height: 60),


          SlideTransition(
            position: _slideAnimation,
            child: Container(
              
              height: size.height / 2,
              width: size.width,
              decoration: BoxDecoration(
                
                borderRadius: BorderRadius.circular(20),
                color: kblackcolor,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/NoNet.png', fit: BoxFit.contain),
                    BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
                      child: Container(color: Colors.black.withOpacity(0.3)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          /*Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Text(
                    _displayText,
                    style: GoogleFonts.agbalumo(
                      color: kgreencolor,
                      fontSize: 40,
                    ),
                  ),
                ),
              ),
            ],
          ),*/
          Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        'Exchange Anywhere.\nNo Internet Required',
        textAlign: TextAlign.center,
        style: GoogleFonts.agbalumo(
          color: Colors.white70,
          fontSize: 22,
        ),
      ),


     
    ],
  ),
),

          const SizedBox(height: 90),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 600),
                  pageBuilder: (_, __, ___) => DifferentWalletScreen(),
                  transitionsBuilder: (_, animation, __, child) {
                    final tween = Tween(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).chain(CurveTween(curve: Curves.easeOutCubic));
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
                ),
              );
            },
            child: customContainer(
              40,
              size.width * 0.8,
              BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    spreadRadius: 0.1,
                    blurRadius: 4,
                    blurStyle: BlurStyle.outer,
                    color: kgreycolor,
                  ),
                ],
                borderRadius: BorderRadius.circular(20),
                color: kBtcColor,
              ),
              Center(
                child: Text(
                  'Get Started',
                  style: TextStyle(color: kwhitecolor),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
