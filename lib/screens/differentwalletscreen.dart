import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/namebitcoinwalletscreen.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLanguageDialog();
    });
  }

  Future<void> _showLanguageDialog() async {
    final chosenLang = await showDialog<String>(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 59, 57, 57),
          title: Text(
            'Choose your language',
            style: GoogleFonts.poppins(color: kwhitecolor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('English', style: TextStyle(color: kwhitecolor)),
                onTap: () => Navigator.pop(context, 'en'),
              ),
              ListTile(
                title: Text('French', style: TextStyle(color: kwhitecolor)),
                onTap: () => Navigator.pop(context, 'fr'),
              ),
              ListTile(
                title: Text('Spanish', style: TextStyle(color: kwhitecolor)),
                onTap: () => Navigator.pop(context, 'es'),
              ),
            ],
          ),
        );
      },
    );

    if (chosenLang != null) {
      context.setLocale(Locale(chosenLang));
      await _storage.write(key: 'language', value: chosenLang);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      
      appBar: AppBar(
        
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(onPressed: _showLanguageDialog, icon: Icon(Icons.more_vert)
          )
        ],
        backgroundColor: kblackcolor,
        iconTheme: IconThemeData(color: kgreencolor),
        title: Text(
          tr('intro1_text'),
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
              child: Padding(
                padding: const EdgeInsets.only(left: 20,right: 20),
                child: Text(
                  tr('intro2_text'),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.2,
                    letterSpacing: 0.0,
                    color: kwhitecolor,
                  ),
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
                          Namebitcoinwalletscreen(type: WalletType.bitcoin),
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
                        tr('bitcoin_text'),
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
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 500),
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          Namebitcoinwalletscreen(type: WalletType.lightning),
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
                          backgroundImage: AssetImage('assets/lit.png'),
                        ),
                      ),
                      Text(
                        tr('lgtn_text'),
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
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 500),
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          Namebitcoinwalletscreen(type: WalletType.cngn),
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
                          backgroundImage: AssetImage('assets/cngn.jpg'),
                        ),
                      ),
                      Text(
                        tr('cngn_text'),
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
              child: InkWell(
                onTap: () {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) =>
            Namebitcoinwalletscreen(type: WalletType.trx),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: curve));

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
                          child: SvgPicture.asset("assets/trx.svg", height: 40),
                        ),
                      ),
                      Text(
                        tr('trx_text'),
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
          ],
        ),
      ),
    );
  }
}
