import std;
import digest_farm from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for alg_i in 4 {
        for split_at in 0..6 {
            let alg = if alg_i == 0 { 64 } else if alg_i == 1 { 32 } else if alg_i == 2 { 128 } else { 0 };
            let msg = "abcde";
            var h: u64 = 0;
            let rc = digest_farm::stable_hash(msg, alg, h);
            let expected = alg == 64;
            let actual = rc == 0;
            var st = digest_farm::FarmState { .. };
            digest_farm::update(st, msg[..split_at]);
            digest_farm::update(st, msg[split_at..]);
            let stream_h = digest_farm::finalize(st);
            let post = if expected { h == stream_h && h != 0 } else { h == 0 && rc != 0 };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
}
