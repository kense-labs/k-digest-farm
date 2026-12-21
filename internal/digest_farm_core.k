namespace digest_farm_core;

import std;

inline fn fmix64(k: u64) -> u64 {
    var x = k;
    x ^= x >> 33;
    x *= 0xff51afd7ed558ccd;
    x ^= x >> 33;
    x *= 0xc4ceb9fe1a85ec53;
    x ^= x >> 33;
    return x;
}

inline fn farm_update(state: u64, chunk: const u8[:]) -> u64 {
    var h = state;
    for i in chunk.len {
        h ^= (chunk[i] as u64) + 0x9e3779b97f4a7c15 + (h << 6) + (h >> 2);
    }
    return h;
}
