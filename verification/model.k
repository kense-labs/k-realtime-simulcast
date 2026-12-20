import std;
import realtime_simulcast from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let bws = [100, 150, 500, 1500];
    let hs = [180, 360, 720];
    for bi in 4 {
        for hi in 3 {
            for hi_act in 2 {
                let r = realtime_simulcast::choose_layer(bws[bi], hs[hi], true, true, hi_act == 1);
                let want_l = if hi_act == 1 && bws[bi] >= 1500 && hs[hi] >= 720 { 2 }
                    else if bws[bi] >= 500 && hs[hi] >= 360 { 1 }
                    else if bws[bi] >= 150 && hs[hi] >= 180 { 0 }
                    else { -1 };
                let exp = want_l >= 0;
                let post = if exp {
                    r.rc == 0 && r.layer == want_l && r.bitrate_kbps <= bws[bi] && r.height <= hs[hi]
                } else {
                    r.rc == 2 && r.layer == -1
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
