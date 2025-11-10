#![allow(clippy::unwrap_used)]

use bitcoin::Network;
use bip39::{Language, Mnemonic};
use bitcoin::bip32::{DerivationPath, ExtendedPrivKey};
use bitcoin::secp256k1::{
    ecdh::SharedSecret, PublicKey as SecpPublicKey, Secp256k1, SecretKey, XOnlyPublicKey,
};
use flutter_rust_bridge::frb;
use rand::rngs::OsRng;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use hex;
 

pub fn  greeting_from_rust() -> String {
        "Hello World".to_string()
}


#[derive(Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SilentPaymentAddress {
    pub address: String,
    pub scan_pubkey: String,
    pub spend_pubkey: String,
    pub network: String,
}

#[derive(Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SilentPaymentOutput {
    pub ephemeral_pubkey: String,
    pub output_pubkey: String,
    pub tweaked_output_key: String,
    pub sp_address: String,
    pub network: String,
}

#[derive(Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct WalletKeys {
    pub spend_priv: String,
    pub scan_priv: String,
    pub spend_pub: String,
    pub scan_pub: String,
    pub network: String,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
pub struct TransactionResult {
    pub psbt_base64: String,
    pub raw_tx_hex: String,
    pub txid: String,
    pub network: String,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ScannedOutput {
    pub output_pubkey: String,
    pub value: u64,
    pub txid: String,
    pub vout: u32,
    pub tweak_data: String,
}

// Internal helpers (no frb export—pure Rust)
fn pubkey_to_hex(pk: &SecpPublicKey) -> String {
    hex::encode(pk.serialize())
}

fn sk_to_hex(sk: &SecretKey) -> String {
    hex::encode(sk.secret_bytes())
}

fn derive_xprv_from_mnemonic(
    mnemonic_str: &str,
    passphrase: &str,
    derivation_path: &str,
    network: Network,
) -> Result<ExtendedPrivKey, String> {
    let mnemonic = Mnemonic::parse_in(Language::English, mnemonic_str)
        .map_err(|e| format!("invalid mnemonic: {}", e))?;
    let seed = mnemonic.to_seed(passphrase);
    let xprv = ExtendedPrivKey::new_master(network, &seed)
        .map_err(|e| format!("master key generation failed: {}", e))?;
    let path = derivation_path
        .parse::<DerivationPath>()
        .map_err(|e| format!("invalid derivation path: {}", e))?;
    let secp = Secp256k1::new();
    xprv.derive_priv(&secp, &path)
        .map_err(|e| format!("key derivation failed: {}", e))
}

fn tagged_hash(tag: &str, msg: &[u8]) -> [u8; 32] {
    let tag_hash = Sha256::digest(tag.as_bytes());
    let mut hasher = Sha256::new();
    hasher.update(&tag_hash);
    hasher.update(&tag_hash);
    hasher.update(msg);
    let out = hasher.finalize();
    let mut arr = [0u8; 32];
    arr.copy_from_slice(&out);
    arr
}

fn encode_silent_payment_address(
    scan_pubkey: &SecpPublicKey,
    spend_pubkey: &SecpPublicKey,
    is_testnet: bool,
) -> Result<String, String> {
    let version = if is_testnet { 0x02 } else { 0x01 };
    let mut data = Vec::with_capacity(67);
    data.push(version);
    data.extend_from_slice(&scan_pubkey.serialize());
    data.extend_from_slice(&spend_pubkey.serialize());
    let prefix = if is_testnet { "tsp1" } else { "sp1" };
    Ok(format!("{}{}", prefix, hex::encode(&data)))
}

fn decode_silent_payment_address(address: &str) -> Result<(SecpPublicKey, SecpPublicKey), String> {
    let (expected_version, hex_data) = if let Some(stripped) = address.strip_prefix("sp1") {
        (0x01, stripped)
    } else if let Some(stripped) = address.strip_prefix("tsp1") {
        (0x02, stripped)
    } else {
        return Err("invalid silent payment address prefix".into());
    };
    let data = hex::decode(hex_data).map_err(|_| "invalid hex encoding")?;
    if data.len() != 67 {
        return Err(format!("invalid address length: expected 67, got {}", data.len()));
    }
    if data[0] != expected_version {
        return Err("version mismatch".into());
    }
    let scan_pubkey = SecpPublicKey::from_slice(&data[1..34])
        .map_err(|e| format!("invalid scan pubkey: {}", e))?;
    let spend_pubkey = SecpPublicKey::from_slice(&data[34..67])
        .map_err(|e| format!("invalid spend pubkey: {}", e))?;
    Ok((scan_pubkey, spend_pubkey))
}

fn generate_shared_secret(
    input_privkey: &SecretKey,
    scan_pubkey: &SecpPublicKey,
    input_pubkeys: &[SecpPublicKey],
) -> Result<[u8; 32], String> {
    let secp = Secp256k1::new();
    let ecdh_shared = SharedSecret::new(scan_pubkey, input_privkey);
    let mut input_pubkey_sum = input_pubkeys[0];
    for pk in &input_pubkeys[1..] {
        input_pubkey_sum = input_pubkey_sum.combine(pk)
            .map_err(|_| "failed to combine input pubkeys".to_string())?;
    }
    let mut msg = Vec::new();
    msg.extend_from_slice(ecdh_shared.as_ref());
    msg.extend_from_slice(&input_pubkey_sum.serialize());
    Ok(tagged_hash("BIP0352/SharedSecret", &msg))
}

fn create_silent_payment_output(
    input_privkey: &SecretKey,
    scan_pubkey: &SecpPublicKey,
    spend_pubkey: &SecpPublicKey,
    input_pubkeys: &[SecpPublicKey],
    output_index: u32,
) -> Result<(XOnlyPublicKey, [u8; 32]), String> {
    let secp = Secp256k1::new();
    let shared_secret = generate_shared_secret(input_privkey, scan_pubkey, input_pubkeys)?;
    let mut tweak_data = Vec::from(shared_secret);
    tweak_data.extend_from_slice(&output_index.to_le_bytes());
    let tweak_hash = tagged_hash("BIP0352/Tweak", &tweak_data);
    let tweak_scalar = SecretKey::from_slice(&tweak_hash)
        .map_err(|_| "invalid tweak scalar".to_string())?;
    let tweak_point = SecpPublicKey::from_secret_key(&secp, &tweak_scalar);
    let output_pubkey = spend_pubkey.combine(&tweak_point)
        .map_err(|_| "failed to create output pubkey".to_string())?;
    let xonly = XOnlyPublicKey::from_slice(&output_pubkey.serialize()[1..33])
        .map_err(|_| "failed to create x-only pubkey".to_string())?;
    Ok((xonly, tweak_hash))
}

fn scan_for_outputs(
    scan_privkey: &SecretKey,
    spend_pubkey: &SecpPublicKey,
    ephemeral_pubkey: &SecpPublicKey,
    input_pubkeys: &[SecpPublicKey],
    outputs: &[(XOnlyPublicKey, u64)],
) -> Result<Vec<(usize, [u8; 32])>, String> {
    let secp = Secp256k1::new();
    let mut matches = Vec::new();
    let shared_secret = generate_shared_secret(scan_privkey, ephemeral_pubkey, input_pubkeys)?;
    for (idx, (output_xonly, _value)) in outputs.iter().enumerate() {
        let mut tweak_data = Vec::from(shared_secret);
        tweak_data.extend_from_slice(&(idx as u32).to_le_bytes());
        let tweak_hash = tagged_hash("BIP0352/Tweak", &tweak_data);
        let tweak_scalar = match SecretKey::from_slice(&tweak_hash) {
            Ok(s) => s,
            Err(_) => continue,
        };
        let tweak_point = SecpPublicKey::from_secret_key(&secp, &tweak_scalar);
        let expected_pubkey = match spend_pubkey.combine(&tweak_point) {
            Ok(p) => p,
            Err(_) => continue,
        };
        let expected_xonly = match XOnlyPublicKey::from_slice(&expected_pubkey.serialize()[1..33]) {
            Ok(x) => x,
            Err(_) => continue,
        };
        if &expected_xonly == output_xonly {
            matches.push((idx, tweak_hash));
        }
    }
    Ok(matches)
}



/// Generate Silent Payment address from mnemonic (converted from FFI)
#[frb(sync)]
pub fn sp_generate_address_from_mnemonic(
    mnemonic: String,
    spend_path: String,
    scan_path: String,
    passphrase: String,
    is_testnet: bool,  // u8 -> bool for frb ease
) -> Result<SilentPaymentAddress, String> {
    let spend_path = if spend_path.is_empty() {
        "m/352h/0h/0h/0/0".to_string()
    } else {
        spend_path
    };
    let scan_path = if scan_path.is_empty() {
        "m/352h/0h/0h/1/0".to_string()
    } else {
        scan_path
    };
    let network = if is_testnet { Network::Testnet } else { Network::Bitcoin };
    let secp = Secp256k1::new();
    let spend_xprv = derive_xprv_from_mnemonic(&mnemonic, &passphrase, &spend_path, network)?;
    let scan_xprv = derive_xprv_from_mnemonic(&mnemonic, &passphrase, &scan_path, network)?;
    let spend_pubkey = SecpPublicKey::from_secret_key(&secp, &spend_xprv.private_key);
    let scan_pubkey = SecpPublicKey::from_secret_key(&secp, &scan_xprv.private_key);
    let address = encode_silent_payment_address(&scan_pubkey, &spend_pubkey, is_testnet)?;
    Ok(SilentPaymentAddress {
        address,
        scan_pubkey: pubkey_to_hex(&scan_pubkey),
        spend_pubkey: pubkey_to_hex(&spend_pubkey),
        network: format!("{:?}", network),
    })
}

/// Create Silent Payment output (converted from FFI)
#[frb(sync)]
pub fn sp_create_output(
    recipient_address: String,
    input_privkey_hex: String,
    input_pubkeys_json: String,  // JSON string of ["hex1", "hex2"] -> Vec<String>
    output_index: u32,
    is_testnet: bool,
) -> Result<SilentPaymentOutput, String> {
    let (scan_pubkey, spend_pubkey) = decode_silent_payment_address(&recipient_address)?;
    let input_privkey_bytes = hex::decode(&input_privkey_hex)
        .map_err(|_| "invalid input privkey hex".to_string())?;
    let input_privkey = SecretKey::from_slice(&input_privkey_bytes)
        .map_err(|_| "invalid input privkey".to_string())?;
    let input_pubkeys_arr: Vec<String> = serde_json::from_str(&input_pubkeys_json)
        .map_err(|_| "invalid input pubkeys json".to_string())?;
    let mut input_pubkeys = Vec::new();
    for hex_str in input_pubkeys_arr {
        let bytes = hex::decode(&hex_str)
            .map_err(|_| "invalid pubkey hex".to_string())?;
        let pubkey = SecpPublicKey::from_slice(&bytes)
            .map_err(|_| "invalid pubkey".to_string())?;
        input_pubkeys.push(pubkey);
    }
    if input_pubkeys.is_empty() {
        return Err("no input pubkeys provided".to_string());
    }
    let (output_xonly, _tweak) = create_silent_payment_output(
        &input_privkey,
        &scan_pubkey,
        &spend_pubkey,
        &input_pubkeys,
        output_index,
    )?;
    let secp = Secp256k1::new();
    let ephemeral_pubkey = SecpPublicKey::from_secret_key(&secp, &input_privkey);
    let network = if is_testnet { Network::Testnet } else { Network::Bitcoin };
    Ok(SilentPaymentOutput {
        ephemeral_pubkey: pubkey_to_hex(&ephemeral_pubkey),
        output_pubkey: hex::encode(output_xonly.serialize()),
        tweaked_output_key: hex::encode(output_xonly.serialize()),
        sp_address: recipient_address,
        network: format!("{:?}", network),
    })
}

// Tests (unchanged—frb ignores)
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_address_encoding_decoding() {
        let secp = Secp256k1::new();
        let mut rng = OsRng;
        let scan_sk = SecretKey::new(&mut rng);
        let spend_sk = SecretKey::new(&mut rng);
        let scan_pk = SecpPublicKey::from_secret_key(&secp, &scan_sk);
        let spend_pk = SecpPublicKey::from_secret_key(&secp, &spend_sk);
        let address = encode_silent_payment_address(&scan_pk, &spend_pk, false).unwrap();
        let (decoded_scan, decoded_spend) = decode_silent_payment_address(&address).unwrap();
        assert_eq!(scan_pk, decoded_scan);
        assert_eq!(spend_pk, decoded_spend);
    }

    #[test]
    fn test_output_creation_and_scanning() {
        let secp = Secp256k1::new();
        let mut rng = OsRng;
        let scan_sk = SecretKey::new(&mut rng);
        let spend_sk = SecretKey::new(&mut rng);
        let scan_pk = SecpPublicKey::from_secret_key(&secp, &scan_sk);
        let spend_pk = SecpPublicKey::from_secret_key(&secp, &spend_sk);
        let input_sk = SecretKey::new(&mut rng);
        let input_pk = SecpPublicKey::from_secret_key(&secp, &input_sk);
        let input_pubkeys = vec![input_pk];
        let (output_xonly, _) = create_silent_payment_output(
            &input_sk,
            &scan_pk,
            &spend_pk,
            &input_pubkeys,
            0,
        ).unwrap();
        let outputs = vec![(output_xonly, 100000)];
        let matches = scan_for_outputs(
            &scan_sk,
            &spend_pk,
            &input_pk,
            &input_pubkeys,
            &outputs,
        ).unwrap();
        assert_eq!(matches.len(), 1);
        assert_eq!(matches[0].0, 0);
    }
}