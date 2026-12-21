namespace realtime_simulcast;
import std;
import .internal.realtime_simulcast_core;

struct LayerChoice {
    ok:           bool = false,
    rc:           i64  = 0,
    layer:        i64  = -1, // 0=low(180p), 1=mid(360p), 2=high(720p)
    bitrate_kbps: i64  = 0,
    height:       i64  = 0,
}

inline fn simulcast_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_bandwidth_or_height"; }
    if rc == 2 { return "no_eligible_simulcast_layer"; }
    return "unknown_simulcast_error";
}

inline fn choose_layer(
    bw_kbps:     i64,
    max_h:       i64,
    low_active:  bool,
    mid_active:  bool,
    high_active: bool,
) -> LayerChoice {
    if bw_kbps <= 0 || max_h < 180 {
        return LayerChoice { ok: false, rc: 1, .. };
    }
    let low_kbps:  i64 = 150;
    let mid_kbps:  i64 = 500;
    let high_kbps: i64 = 1500;

    if high_active && bw_kbps >= high_kbps && max_h >= 720 {
        return LayerChoice { ok: true, rc: 0, layer: 2, bitrate_kbps: high_kbps, height: realtime_simulcast_core::layer_height(2) };
    }
    if mid_active && bw_kbps >= mid_kbps && max_h >= 360 {
        return LayerChoice { ok: true, rc: 0, layer: 1, bitrate_kbps: mid_kbps, height: realtime_simulcast_core::layer_height(1) };
    }
    if low_active && bw_kbps >= low_kbps && max_h >= 180 {
        return LayerChoice { ok: true, rc: 0, layer: 0, bitrate_kbps: low_kbps, height: realtime_simulcast_core::layer_height(0) };
    }
    return LayerChoice { ok: false, rc: 2, .. };
}
