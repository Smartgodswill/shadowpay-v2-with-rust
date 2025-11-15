import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/main.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/wallets_services/walletservice.dart' show SpWallet;

class TestUi extends StatefulWidget {
  TestUi({super.key});

  @override
  State<TestUi> createState() => _TestUiState();
}

class _TestUiState extends State<TestUi> {





  Future<void> _testSilentPaymentTransaction ()async {
    

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kblackcolor,
      body: Column(
        children: [
          SizedBox(height: 60),
          Text(
            'Test silent payment transactions',
            style: TextStyle(color: kwhitecolor, fontSize: 20),
          ),

          SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: TextFormField(
              style: TextStyle(color: kwhitecolor),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: TextFormField(
              style: TextStyle(color: kwhitecolor),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          SizedBox(height: 50),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: InkWell(
              onTap: () {},
              child: customContainer(
                50,
                250,
                BoxDecoration(
                  color: kgreencolor,
                  borderRadius: BorderRadius.circular(20),
                ),
                Center(child: Text('send')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
