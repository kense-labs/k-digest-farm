namespace digest_farm;

import std;
import .internal.digest_farm_core;

struct FarmState {
    acc:       u64 = 0x9ae16a3b2f90404f,
    total_len: i64 = 0,
}

inline fn farm_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "unknown_algorithm_id";
}

inline fn reset(st: FarmState&) {
    st.acc = 0x9ae16a3b2f90404f;
    st.total_len = 0;
}

inline fn update(st: FarmState&, chunk: const u8[:]) {
    st.acc = digest_farm_core::farm_update(st.acc, chunk);
    st.total_len += chunk.len;
}

inline fn finalize(st: FarmState&) -> u64 {
    return digest_farm_core::fmix64(st.acc ^ (st.total_len as u64));
}

inline fn hash64(data: const u8[:]) -> u64 {
    let acc = digest_farm_core::farm_update(0x9ae16a3b2f90404f, data);
    return digest_farm_core::fmix64(acc ^ (data.len as u64));
}

inline fn hash64_seeded(data: const u8[:], seed: u64) -> u64 {
    let acc = digest_farm_core::farm_update(0x9ae16a3b2f90404f ^ seed, data);
    return digest_farm_core::fmix64(acc ^ (data.len as u64));
}

inline fn hash32(data: const u8[:]) -> u32 {
    let h = hash64(data);
    return ((h ^ (h >> 32)) & 0xffffffff) as! u32;
}

inline fn stable_hash(data: const u8[:], alg_id: i64, out_hash: u64&) -> i64 {
    if alg_id != 64 {
        out_hash = 0;
        return 1;
    }
    out_hash = hash64(data);
    return 0;
}

inline fn hex_digest(data: const u8[:], alg_id: i64, out: u8[>..]&) -> i64 {
    var h: u64 = 0;
    let rc = stable_hash(data, alg_id, h);
    if rc != 0 { return rc; }
    let hex = "0123456789abcdef";
    var buf: u8[16] = [0; 16];
    for i in 16 {
        buf[15 - i] = hex[((h >> (i * 4)) & 15) as i64];
    }
    out.append(buf[..]);
    return 0;
}
