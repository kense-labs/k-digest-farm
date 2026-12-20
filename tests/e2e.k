import std;
import digest_farm from "..";

fn main() {
    var h_full: u64 = 0;
    assert(digest_farm::stable_hash("hello world!", 64, h_full) == 0 && h_full != 0);

    // Streaming chunked update matches whole-buffer stable_hash identically
    var st = digest_farm::FarmState { .. };
    digest_farm::update(st, "hello ");
    digest_farm::update(st, "world!");
    assert(digest_farm::finalize(st) == h_full);

    // Unknown algorithm id rejected without downgrade
    var h_bad: u64 = 99;
    let rc_b = digest_farm::stable_hash("abc", 32, h_bad);
    assert(rc_b == 1 && h_bad == 0 && digest_farm::farm_diagnostic(rc_b) == "unknown_algorithm_id");
    print("E2E OK");
}
