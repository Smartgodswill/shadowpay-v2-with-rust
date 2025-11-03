import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/rust_bridge.dart';
import 'package:ratel_wallet/screens/introscreen.dart';
import 'package:ratel_wallet/services/bitcoinwalletserviceprovider.dart'; // your Rust FFI bridge

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(  MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Walletprovider()),
      ],
      child: const MyApp(),
    ),);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Silent Payment Wallet',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const WalletHome(),
    );
  }
}

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> {
  @override
  void initState() {
    super.initState();
   // _createWallet();
  }

  /*Future<void> _createWallet() async {
    try {
      final spWallet = SpWallet();

      // 1️⃣ Create a BIP39 mnemonic
      final mnemonicObj = await Mnemonic.create(WordCount.Words12);
      final mnemonic = mnemonicObj.asString();

      final silentResult = await spWallet.generateSilentAddress(
        mnemonic: mnemonic,
        isTestnet: true,
      );

      print("🔗 Rust returned silentResult: $silentResult");

     final silentAddress = silentResult['sp_address'];

      final bitcoinWallet = await spWallet.createWallet(
        network: Network.Testnet,
        mnemonic: mnemonic,
      );

      final combined = {
        ...bitcoinWallet.map((key, value) => MapEntry(key, value.toString())),
        'silent_address': silentAddress,
        'mnemonic': mnemonic,
      };

      setState(() {
        _walletData = combined;
        _isLoading = false;
      });

      print("✅ Mnemonic: $mnemonic");
      print("✅ Silent Address: $silentAddress");
      print("✅ Bitcoin Address: ${bitcoinWallet['bitcoin_address']}");
    } catch (e, st) {
      print("❌ Wallet creation error: $e\n$st");
      setState(() {
        _walletData = {'error': e.toString()};
        _isLoading = false;
      });
    }
  }*/

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Introscreen()
      
      /*Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _walletData == null
                ? const Text("Error generating wallet")
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      child: Text(
                        const JsonEncoder.withIndent('  ').convert(_walletData),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
      ),*/
    );
  }
}
