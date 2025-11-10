import 'package:flutter/material.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/theme/colors.dart';

class SendBitcoinScreen extends StatefulWidget {
  final Usersdatamodels wallet;
  final bool isDarkMode;
  final bool isSilentPayment;
  final String ammount;
  const SendBitcoinScreen({
    super.key,
    required this.wallet,
    required this.isDarkMode,
    required this.isSilentPayment,
    required this.ammount,
  });

  @override
  State<SendBitcoinScreen> createState() => _SendBitcoinScreenState();
}

class _SendBitcoinScreenState extends State<SendBitcoinScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: widget.isDarkMode ? kblackcolor : kdarkblackcolor,
      appBar: AppBar(
        backgroundColor: widget.isDarkMode ? kblackcolor : kdarkblackcolor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: IconThemeData(color: kgreencolor),
        title: Text('Send Bitcoin', style: TextStyle(color: kwhitecolor)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '₿${widget.ammount}',
                  style: TextStyle(color: kwhitecolor, fontSize: 25),
                ),
              ],
            ),
            SizedBox(height: 45),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 30,bottom: 6),
                  child: Text(
                    'Enter address',
                    style: TextStyle(color: kwhitecolor, fontSize: 15),
                  ),
                ),
                
              ],
            ),
            customContainer(70,size.width*0.9, BoxDecoration(
              boxShadow: [
                      BoxShadow(
                        blurRadius: 2,
                        spreadRadius: 0.1,
                        offset: const Offset(0.8, 3),
                        color: widget.isDarkMode
                            ?kgreencolor
                            : kbackgrounWhite,
                      ),
                    ],
              color: widget.isDarkMode?kdarkblackcolor:kblackcolor,
              borderRadius: BorderRadius.circular(20)
            ),Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  decoration: InputDecoration(
                    suffixIcon: Icon(Icons.qr_code_scanner,color: kwhitecolor,),
                    border: InputBorder.none,
                    hintText: "tb1xxxxxxxxxxxxxxxxxx..",
                    hintStyle: TextStyle(color: kgreycolor)
                  ),
                ),
              ),
            )),
             SizedBox(height: 45),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 30,bottom: 6),
                  child: Text(
                    'Enter ammount',
                    style: TextStyle(color: kwhitecolor, fontSize: 15),
                  ),
                ),
              ],
            ),
            customContainer(70,size.width*0.9, BoxDecoration(
              boxShadow: [
                      BoxShadow(
                        blurRadius: 2,
                        spreadRadius: 0.1,
                        offset: const Offset(0.8, 3),
                        color: widget.isDarkMode
                            ?kgreencolor
                            : kbackgrounWhite,
                      ),
                    ],
              color: widget.isDarkMode?kdarkblackcolor:kblackcolor,
              borderRadius: BorderRadius.circular(20)
            ),Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: TextFormField(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "0.00",
                    hintStyle: TextStyle(color: kgreycolor)
                  ),
                ),
              ),
            )),
            SizedBox(height: 45),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 30,bottom: 6),
                  child: Text(
                    'Description (optional)',
                    style: TextStyle(color: kwhitecolor, fontSize: 15),
                  ),
                ),
              ],
            ),
            customContainer(160,size.width*0.9, BoxDecoration(
              boxShadow: [
                      BoxShadow(
                        blurRadius: 2,
                        spreadRadius: 0.1,
                        offset: const Offset(0.8, 3),
                        color: widget.isDarkMode
                            ?kgreencolor
                            : kbackgrounWhite,
                      ),
                    ],
              color: widget.isDarkMode?kdarkblackcolor:kblackcolor,
              borderRadius: BorderRadius.circular(20)
            ),Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 20,top: 2,right: 20),
                child: TextFormField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    border:InputBorder.none,
                    hintText: "Note...",
                    hintStyle: TextStyle(color: kgreycolor)
                  ),
                ),
              ),
            )),
            SizedBox(height: 67,),
            customContainer(49,size.width*0.8, BoxDecoration(
              boxShadow: [
                      BoxShadow(
                        blurRadius: 2,
                        spreadRadius: 0.1,
                        offset: const Offset(0.8, 3),
                        color: widget.isDarkMode
                            ?kgreencolor
                            : kgreencolor,
                      ),
                    ],
              color: widget.isDarkMode?kgreencolor:kgreencolor,
              borderRadius: BorderRadius.circular(90)
            ),Center(
              child: Text(
                    'Send',
                    style: TextStyle(color: kwhitecolor, fontSize: 18),
                  ),
            )),
          ],
        ),
      ),
    );
  }
}
