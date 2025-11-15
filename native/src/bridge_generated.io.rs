use super::*;
// Section: wire functions

#[no_mangle]
pub extern "C" fn wire_greeting_from_rust(port_: i64) {
    wire_greeting_from_rust_impl(port_)
}

#[no_mangle]
pub extern "C" fn wire_sp_generate_address_from_mnemonic(
    port_: i64,
    mnemonic: *mut wire_uint_8_list,
    spend_path: *mut wire_uint_8_list,
    scan_path: *mut wire_uint_8_list,
    passphrase: *mut wire_uint_8_list,
    is_testnet: bool,
) {
    wire_sp_generate_address_from_mnemonic_impl(
        port_, mnemonic, spend_path, scan_path, passphrase, is_testnet,
    )
}

#[no_mangle]
pub extern "C" fn wire_sp_create_output(
    port_: i64,
    recipient_address: *mut wire_uint_8_list,
    input_privkey_hex: *mut wire_uint_8_list,
    input_pubkeys_json: *mut wire_uint_8_list,
    smallest_outpoint_hex: *mut wire_uint_8_list,
    output_index: u32,
    is_testnet: bool,
) {
    wire_sp_create_output_impl(
        port_,
        recipient_address,
        input_privkey_hex,
        input_pubkeys_json,
        smallest_outpoint_hex,
        output_index,
        is_testnet,
    )
}

#[no_mangle]
pub extern "C" fn wire_sp_scan_transactions(
    port_: i64,
    scan_privkey_hex: *mut wire_uint_8_list,
    spend_pubkey_hex: *mut wire_uint_8_list,
    tx_hexes: *mut wire_StringList,
) {
    wire_sp_scan_transactions_impl(port_, scan_privkey_hex, spend_pubkey_hex, tx_hexes)
}

// Section: allocate functions

#[no_mangle]
pub extern "C" fn new_StringList_0(len: i32) -> *mut wire_StringList {
    let wrap = wire_StringList {
        ptr: support::new_leak_vec_ptr(<*mut wire_uint_8_list>::new_with_null_ptr(), len),
        len,
    };
    support::new_leak_box_ptr(wrap)
}

#[no_mangle]
pub extern "C" fn new_uint_8_list_0(len: i32) -> *mut wire_uint_8_list {
    let ans = wire_uint_8_list {
        ptr: support::new_leak_vec_ptr(Default::default(), len),
        len,
    };
    support::new_leak_box_ptr(ans)
}

// Section: related functions

// Section: impl Wire2Api

impl Wire2Api<String> for *mut wire_uint_8_list {
    fn wire2api(self) -> String {
        let vec: Vec<u8> = self.wire2api();
        String::from_utf8_lossy(&vec).into_owned()
    }
}
impl Wire2Api<Vec<String>> for *mut wire_StringList {
    fn wire2api(self) -> Vec<String> {
        let vec = unsafe {
            let wrap = support::box_from_leak_ptr(self);
            support::vec_from_leak_ptr(wrap.ptr, wrap.len)
        };
        vec.into_iter().map(Wire2Api::wire2api).collect()
    }
}

impl Wire2Api<Vec<u8>> for *mut wire_uint_8_list {
    fn wire2api(self) -> Vec<u8> {
        unsafe {
            let wrap = support::box_from_leak_ptr(self);
            support::vec_from_leak_ptr(wrap.ptr, wrap.len)
        }
    }
}
// Section: wire structs

#[repr(C)]
#[derive(Clone)]
pub struct wire_StringList {
    ptr: *mut *mut wire_uint_8_list,
    len: i32,
}

#[repr(C)]
#[derive(Clone)]
pub struct wire_uint_8_list {
    ptr: *mut u8,
    len: i32,
}

// Section: impl NewWithNullPtr

pub trait NewWithNullPtr {
    fn new_with_null_ptr() -> Self;
}

impl<T> NewWithNullPtr for *mut T {
    fn new_with_null_ptr() -> Self {
        std::ptr::null_mut()
    }
}

// Section: sync execution mode utility

#[no_mangle]
pub extern "C" fn free_WireSyncReturn(ptr: support::WireSyncReturn) {
    unsafe {
        let _ = support::box_from_leak_ptr(ptr);
    };
}
