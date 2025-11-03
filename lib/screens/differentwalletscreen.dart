import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/namebitcoinwalletscreen.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:uuid/uuid.dart';

class Createdifferentwallet extends StatefulWidget {
  const Createdifferentwallet({super.key});

  @override
  State<Createdifferentwallet> createState() => _CreatedifferentwalletState();
}

class _CreatedifferentwalletState extends State<Createdifferentwallet> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final uuid = const Uuid();
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Future<String?> _showNameDialog() async {
      final controller = TextEditingController();
      return showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: kblackcolor,
            title: Text(
              'Name your wallet',
              style: GoogleFonts.poppins(color: kwhitecolor),
            ),
            content: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'e.g. My BTC Wallet',
                hintStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.black87,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(color: kgreencolor),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(controller.text),
                child: Text(
                  'Next',
                  style: GoogleFonts.poppins(color: kgreencolor),
                ),
              ),
            ],
          );
        },
      );
    }

    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: kblackcolor,
        iconTheme: IconThemeData(color: kgreencolor),
        title: Text(
          'Create New Wallet',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            height: 1.2,
            letterSpacing: 0.0,
            color: kwhitecolor,
          ),
        ),
      ),
      backgroundColor: kblackcolor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            Center(
              child: Text(
                'Pick any wallet you want to create ',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  height: 1.2,
                  letterSpacing: 0.0,
                  color: kwhitecolor,
                ),
              ),
            ),
            SizedBox(height: 60),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 500),
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const Namebitcoinwalletscreen(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            var tween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: curve));

                            return SlideTransition(
                              position: animation.drive(tween),
                              child: child,
                            );
                          },
                    ),
                  );
                },
                child: customContainer(
                  60,
                  size.width * 0.8,
                  BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: kgreencolor,
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.transparent,

                          child: SvgPicture.asset(
                            "assets/bitcoin.svg",
                            fit: BoxFit.cover,
                            height: 40, // adjust to fit nicely
                          ),
                        ),
                      ),
                      Text(
                        'Bitcoin(onchain) Wallet',

                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          height: 1.2,
                          letterSpacing: 0.0,
                          color: kwhitecolor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: customContainer(
                60,
                size.width * 0.8,
                BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: kgreencolor,
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        backgroundImage: AssetImage('assets/lit.png'),
                      ),
                    ),
                    Text(
                      'Bitcoin(ligtening) Wallet',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.2,
                        letterSpacing: 0.0,
                        color: kwhitecolor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: customContainer(
                60,
                size.width * 0.8,
                BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: kgreencolor,
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        backgroundImage: AssetImage('assets/cngn.jpg'),
                      ),
                    ),
                    Text(
                      'CNGN Wallet',

                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.2,
                        letterSpacing: 0.0,
                        color: kwhitecolor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: customContainer(
                60,
                size.width * 0.8,
                BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: kgreencolor,
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        backgroundColor: Colors.transparent,
                        child: SvgPicture.asset("assets/trx.svg", height: 40),
                      ),
                    ),
                    Text(
                      'TRX Wallet',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.2,
                        letterSpacing: 0.0,
                        color: kwhitecolor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
