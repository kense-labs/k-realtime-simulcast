import std;
import realtime_simulcast from "..";

fn main() {
    // 01: select high at exact 1500kbps/720p, downgrade to mid on 360p viewport
    let r1 = realtime_simulcast::choose_layer(1500, 720, true, true, true);
    assert(r1.ok && r1.layer == 2 && r1.bitrate_kbps == 1500 && r1.height == 720);
    let r2 = realtime_simulcast::choose_layer(2000, 360, true, true, true);
    assert(r2.ok && r2.layer == 1 && r2.height == 360);

    // 02: diagnostics for insufficient bw, paused layers, bad args
    let e1 = realtime_simulcast::choose_layer(100, 720, true, true, true);
    assert(!e1.ok && e1.rc == 2 && realtime_simulcast::simulcast_diagnostic(e1.rc) == "no_eligible_simulcast_layer");
    let e2 = realtime_simulcast::choose_layer(0, 720, true, true, true);
    assert(!e2.ok && e2.rc == 1 && realtime_simulcast::simulcast_diagnostic(e2.rc) == "invalid_bandwidth_or_height");

    // 03: high paused falls back to mid
    let r3 = realtime_simulcast::choose_layer(3000, 1080, true, true, false);
    assert(r3.ok && r3.layer == 1);
    // diagnostic coverage
    assert(realtime_simulcast::simulcast_diagnostic(0) == "ok");
    assert(realtime_simulcast::simulcast_diagnostic(1) == "invalid_bandwidth_or_height");
    assert(realtime_simulcast::simulcast_diagnostic(2) == "no_eligible_simulcast_layer");
    assert(realtime_simulcast::simulcast_diagnostic(99) == "unknown_simulcast_error");
    assert(realtime_simulcast::simulcast_diagnostic(-1) == "unknown_simulcast_error");
    // edge coverage
    let r4 = realtime_simulcast::choose_layer(200, 180, true, true, true);
    assert(r4.ok && r4.layer == 0 && r4.height == 180);
    print("E2E OK");
}
