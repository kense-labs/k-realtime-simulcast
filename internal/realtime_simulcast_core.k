namespace realtime_simulcast_core;
import std;

inline fn layer_height(layer: i64) -> i64 {
    if layer == 0 { return 180; }
    if layer == 1 { return 360; }
    return 720;
}
