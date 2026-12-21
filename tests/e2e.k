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

    // Reset & reuse
    digest_farm::reset(st);
    digest_farm::update(st, "hello world!");
    assert(digest_farm::finalize(st) == h_full);

    // Direct one-shot helpers
    assert(digest_farm::hash64("hello world!") == h_full);
    assert(digest_farm::hash64_seeded("hello world!", 42) != h_full);
    assert(digest_farm::hash32("abc") != digest_farm::hash32("abd"));
    var hx = str("");
    assert(digest_farm::hex_digest("hello world!", 64, hx) == 0 && hx.len == 16);
    assert(digest_farm::hex_digest("abc", 32, hx) == 1);

    // Unknown algorithm id rejected without downgrade
    var h_bad: u64 = 99;
    let rc_b = digest_farm::stable_hash("abc", 32, h_bad);
    assert(rc_b == 1 && h_bad == 0 && digest_farm::farm_diagnostic(rc_b) == "unknown_algorithm_id");
    print("E2E OK");
}
