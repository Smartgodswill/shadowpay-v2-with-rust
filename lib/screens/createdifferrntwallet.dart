import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/theme/colors.dart';

class Createdifferentwallet extends StatefulWidget {
  const Createdifferentwallet({super.key});

  @override
  State<Createdifferentwallet> createState() => _CreatedifferentwalletState();
}

class _CreatedifferentwalletState extends State<Createdifferentwallet> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kblackcolor,
        iconTheme: IconThemeData(color: kgreencolor,),
        title: Text('Create New Wallet',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              height: 1.2,
              letterSpacing: 0.0,
              color: kwhitecolor,
            )),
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
              child: customContainer(60, size.width*0.8, BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: kgreencolor
              ),Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(backgroundColor: kgreycolor,),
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
              )),
            )
            ,Padding(
              padding: const EdgeInsets.all(8.0),
              child: customContainer(60, size.width*0.8, BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: kgreencolor
              ),Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(backgroundColor: kgreycolor,),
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
              )),
            ),
    Padding(
              padding: const EdgeInsets.all(8.0),
              child: customContainer(60, size.width*0.8, BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: kgreencolor
              ),Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(backgroundColor: kgreycolor,),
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
              )),
            )
          ],
        ),
      ),
    );
  }
}
