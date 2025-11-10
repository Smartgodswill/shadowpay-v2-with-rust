import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletAuth/bloc/wallet_auth_bloc.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletcreation/bloc/createbitcoinwalllet_bloc.dart';
import 'package:ratel_wallet/rust_bridgecreationwallet.dart'; // Assuming this is still needed; remove if unused
import 'package:ratel_wallet/screens/landingscreen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'bridge_generated.dart'; // Or 'bridge/bridge_generated.dart' if in subfolder
import 'bridge_definition.dart'; // Same for definition
import 'package:flutter_rust_bridge/flutter_rust_bridge.dart';

ExternalLibrary? dylib;
late final Ratelwallet api;

void initBridge() {
  if (Platform.isAndroid) {
    dylib = DynamicLibrary.open("libratelwallet.so");
  } else if (Platform.isIOS) {
    dylib = DynamicLibrary.process();
  }

  api = RatelwalletImpl(dylib!);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  initBridge();

  // Test the Rust bridge (async, so await it)
  String rustGreeting = 'Fallback: Not loaded';
  try {
    rustGreeting = await api.greetingFromRust(); // Fixed method name (no 's')
    print('✅ Flutter-Rust Test: $rustGreeting'); // Should print "Hello World"
  } catch (e) {
    print('❌ Rust bridge test failed: $e');
  }
  //final spWallet = SpWallet();
  //final selectedLang = 'en';

  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('fr'), Locale('es')],
      path: 'lib/l10n',
      fallbackLocale: Locale('en'),
      child: MyApp(greeting: rustGreeting)
     /* MultiBlocProvider(
        providers: [
        //  BlocProvider(
        //    create: (_) => CreatebitcoinwallletBloc(null, selectedLang),
          ),
          BlocProvider(create: (_) => WalletAuthBloc(spWallet, selectedLang)),
        ],
        child: MyApp(
          greeting: rustGreeting,
        ), // Pass the result to the app if needed
      ),*/
    ),
  );
}

class MyApp extends StatelessWidget {
  final String greeting;
  const MyApp({super.key, required this.greeting});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Silent Payment Wallet',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SizedBox(),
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
    // Optional: Retest or init wallet here if needed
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
      body: LandingScreen(),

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
