namespace realtime_sdp;
import std;
import .internal.realtime_sdp_core;

struct SdpOffer {
    ok:             bool = false,
    rc:             i64  = 0,
    media_sections: i64  = 0,
    has_audio:      bool = false,
    has_video:      bool = false,
    has_ice:        bool = false,
}

inline fn sdp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_sdp_version_or_line"; }
    if rc == 2 { return "missing_required_sdp_origin_or_session"; }
    if rc == 3 { return "sdp_contains_no_media_sections"; }
    return "unknown_sdp_error";
}

fn parse_offer(sdp: const u8[:]) -> SdpOffer {
    if sdp.len < 5 {
        return SdpOffer { ok: false, rc: 1, .. };
    }
    var has_v0 = false;
    var has_o = false;
    var has_s = false;
    var media_count: i64 = 0;
    var audio = false;
    var video = false;
    var ice = false;
    var first = true;

    var start: i64 = 0;
    for i in 0..sdp.len + 1 {
        if i == sdp.len || sdp[i] == 10 {
            var end = i;
            if end > start && sdp[end - 1] == 13 { end -= 1; }
            if end > start {
                let line = sdp[start..end];
                if line.len < 2 || line[1] != 61 {
                    return SdpOffer { ok: false, rc: 1, .. };
                }
                if first {
                    if line != "v=0" { return SdpOffer { ok: false, rc: 1, .. }; }
                    has_v0 = true;
                    first = false;
                }
                if line[0] == 111 { has_o = true; } // 'o'
                else if line[0] == 115 { has_s = true; } // 's'
                else if line[0] == 109 { // 'm'
                    media_count += 1;
                    if realtime_sdp_core::starts_with(line, "m=audio ") { audio = true; }
                    if realtime_sdp_core::starts_with(line, "m=video ") { video = true; }
                } else if realtime_sdp_core::starts_with(line, "a=ice-ufrag:") {
                    ice = true;
                }
            }
            start = i + 1;
        }
    }
    if !has_v0 || !has_o || !has_s {
        return SdpOffer { ok: false, rc: 2, .. };
    }
    if media_count == 0 {
        return SdpOffer { ok: false, rc: 3, .. };
    }
    return SdpOffer { ok: true, rc: 0, media_sections: media_count, has_audio: audio, has_video: video, has_ice: ice };
}
