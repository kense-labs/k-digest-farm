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

inline fn update(st: FarmState&, chunk: const u8[:]) {
    st.acc = digest_farm_core::farm_update(st.acc, chunk);
    st.total_len += chunk.len;
}

inline fn finalize(st: FarmState&) -> u64 {
    return digest_farm_core::fmix64(st.acc ^ (st.total_len as u64));
}

inline fn stable_hash(data: const u8[:], alg_id: i64, out_hash: u64&) -> i64 {
    out_hash = 0;
    if alg_id != 64 {
        return 1;
    }
    var st = FarmState { .. };
    update(st, data);
    out_hash = finalize(st);
    return 0;
}
