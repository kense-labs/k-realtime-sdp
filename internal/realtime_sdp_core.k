namespace realtime_sdp_core;
import std;

inline fn starts_with(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    for i in p.len { if s[i] != p[i] { return false; } }
    return true;
}
