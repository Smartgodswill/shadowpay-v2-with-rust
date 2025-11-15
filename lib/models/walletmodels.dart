// ignore_for_file: non_constant_identifier_names
import 'package:ratel_wallet/customutils/utils.dart';

// wallet model for Bitcoin  wallet

class WalletData {
  final String network;
  final String mnemonic;
  final String address;
  final String externalDescriptor;
  final String internalDescriptor;
  final List<Map<String, dynamic>> transactionsHistory;
  final String balance;
  final String? passcode;
  final String selectedLanguage;
  final WalletType type;
  final String? sp_address;
  final String? sp_scan_pubkey;
  final String? sp_spend_pubkey;
  final String? walletn_name;

  WalletData( {
    required this.mnemonic,
    required this.address,
    required this.externalDescriptor,
    required this.internalDescriptor,
    required this.transactionsHistory,
    required this.balance,
    required this.network,
    required this.type,
    this.passcode,
    this.selectedLanguage = 'en',
    this.sp_address,
    this.sp_scan_pubkey,
    this.sp_spend_pubkey,
    this.walletn_name,
  });

  WalletData copyWith({
    String? mnemonic,
    String? address,
    String? externalDescriptor,
    String? internalDescriptor,
    List<Map<String, dynamic>>? transactionsHistory,
    String? balance,
    String? network,
    String? passcode,
    String? selectedLanguage,
    WalletType? type,
    String? sp_address,
    String? sp_scan_pubkey,
    String? sp_spend_pubkey,
    String? walletn_name,
  }) {
    return WalletData(
      mnemonic: mnemonic ?? this.mnemonic,
      address: address ?? this.address,
      externalDescriptor: externalDescriptor ?? this.externalDescriptor,
      internalDescriptor: internalDescriptor ?? this.internalDescriptor,
      transactionsHistory: transactionsHistory ?? this.transactionsHistory,
      balance: balance ?? this.balance,
      network: network ?? this.network,
      type: type ?? this.type,
      passcode: passcode ?? this.passcode,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      sp_address: sp_address ?? this.sp_address,
      sp_scan_pubkey: sp_scan_pubkey ?? this.sp_scan_pubkey,
      sp_spend_pubkey: sp_spend_pubkey ?? this.sp_spend_pubkey,
      walletn_name: walletn_name??this.walletn_name
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mnemonic': mnemonic,
      'address': address,
      'externalDescriptor': externalDescriptor,
      'internalDescriptor': internalDescriptor,
      'transactionsHistory': transactionsHistory,
      'balance': balance,
      'network': network,
      'type': type.name,
      'passcode': passcode,
      'selectedLanguage': selectedLanguage,
      "sp_address": sp_address,
      "sp_scan_pubkey": sp_spend_pubkey,
      "sp_spend_pubkey": sp_spend_pubkey,
      "wallet_name": walletn_name,
    };
  }

  factory WalletData.fromMap(Map<String, dynamic> map) {
    return WalletData(
      mnemonic: map['mnemonic'],
      address: map['address'],
      externalDescriptor: map['externalDescriptor'] ?? '',
      internalDescriptor: map['internalDescriptor'] ?? '',
      transactionsHistory: List<Map<String, dynamic>>.from(
        map['transactionsHistory'] ?? [],
      ),
      balance: map['balance']?.toString() ?? '0',
      network: map['network'] ?? '',
      type: WalletType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => WalletType.bitcoin,
      ),
      passcode: map['passcode']?.toString(),
      selectedLanguage: map['selectedLanguage'] ?? 'en',
      sp_address: map['sp_address'] ?? '',
      sp_scan_pubkey: map['sp_scan_pubkey'] ?? '',
      sp_spend_pubkey: map['sp_spend_pubkey'] ?? '',
      walletn_name: map['wallet_name'] ?? '',

    );
  }
}

// wallet model for  lightening wallet

class LtNWalletData {
  final String network;
  final String mnemonic;
  final String address;
  final String externalDescriptor;
  final String internalDescriptor;
  final List<Map<String, dynamic>> transactionsHistory;
  final String balance;
  final String? passcode;
  final String selectedLanguage;
  final WalletType type;
  final String? sp_address;
  final String? sp_scan_pubkey;
  final String? sp_spend_pubkey;

  LtNWalletData({
    required this.mnemonic,
    required this.address,
    required this.externalDescriptor,
    required this.internalDescriptor,
    required this.transactionsHistory,
    required this.balance,
    required this.network,
    required this.type,
    this.passcode,
    this.selectedLanguage = 'en',
    this.sp_address,
    this.sp_scan_pubkey,
    this.sp_spend_pubkey,
  });

  WalletData copyWith({
    String? mnemonic,
    String? address,
    String? externalDescriptor,
    String? internalDescriptor,
    List<Map<String, dynamic>>? transactionsHistory,
    String? balance,
    String? network,
    String? passcode,
    String? selectedLanguage,
    WalletType? type,
    String? sp_address,
    String? sp_scan_pubkey,
    String? sp_spend_pubkey,
  }) {
    return WalletData(
      mnemonic: mnemonic ?? this.mnemonic,
      address: address ?? this.address,
      externalDescriptor: externalDescriptor ?? this.externalDescriptor,
      internalDescriptor: internalDescriptor ?? this.internalDescriptor,
      transactionsHistory: transactionsHistory ?? this.transactionsHistory,
      balance: balance ?? this.balance,
      network: network ?? this.network,
      type: type ?? this.type,
      passcode: passcode ?? this.passcode,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      sp_address: sp_address ?? this.sp_address,
      sp_scan_pubkey: sp_scan_pubkey ?? this.sp_scan_pubkey,
      sp_spend_pubkey: sp_spend_pubkey ?? this.sp_spend_pubkey,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mnemonic': mnemonic,
      'address': address,
      'externalDescriptor': externalDescriptor,
      'internalDescriptor': internalDescriptor,
      'transactionsHistory': transactionsHistory,
      'balance': balance,
      'network': network,
      'type': type.name,
      'passcode': passcode,
      'selectedLanguage': selectedLanguage,
      "sp_address": sp_address,
      "sp_scan_pubkey": sp_spend_pubkey,
      "sp_spend_pubkey": sp_spend_pubkey,
    };
  }

  factory LtNWalletData.fromMap(Map<String, dynamic> map) {
    return LtNWalletData(
      mnemonic: map['mnemonic'],
      address: map['address'],
      externalDescriptor: map['externalDescriptor'] ?? '',
      internalDescriptor: map['internalDescriptor'] ?? '',
      transactionsHistory: List<Map<String, dynamic>>.from(
        map['transactionsHistory'] ?? [],
      ),
      balance: map['balance']?.toString() ?? '0',
      network: map['network'] ?? '',
      type: WalletType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => WalletType.bitcoin,
      ),
      passcode: map['passcode']?.toString(),
      selectedLanguage: map['selectedLanguage'] ?? 'en',
      sp_address: map['sp_address'] ?? '',
      sp_scan_pubkey: map['sp_scan_pubkey'] ?? '',
      sp_spend_pubkey: map['sp_spend_pubkey'] ?? '',
    );
  }
}
