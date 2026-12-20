import std;
import realtime_sdp from "..";

fn main() {
    // 01: valid audio+video offer with ICE ufrag
    let offer = "v=0\r\no=- 1 2 IN IP4 127.0.0.1\r\ns=-\r\nm=audio 9 UDP/TLS/RTP/SAVPF 111\r\na=ice-ufrag:k123\r\nm=video 9 UDP/TLS/RTP/SAVPF 96\r\n";
    let r = realtime_sdp::parse_offer(offer);
    assert(r.ok && r.media_sections == 2 && r.has_audio && r.has_video && r.has_ice);

    // 02: diagnostics for bad v=1, missing o=, zero media sections
    let e1 = realtime_sdp::parse_offer("v=1\no=x\ns=-\nm=audio 9 RTP 0");
    assert(!e1.ok && e1.rc == 1 && realtime_sdp::sdp_diagnostic(e1.rc) == "invalid_sdp_version_or_line");
    let e2 = realtime_sdp::parse_offer("v=0\ns=-\nm=audio 9 RTP 0");
    assert(!e2.ok && e2.rc == 2 && realtime_sdp::sdp_diagnostic(e2.rc) == "missing_required_sdp_origin_or_session");
    let e3 = realtime_sdp::parse_offer("v=0\no=x\ns=-");
    assert(!e3.ok && e3.rc == 3 && realtime_sdp::sdp_diagnostic(e3.rc) == "sdp_contains_no_media_sections");

    // 03: audio-only offer
    let r2 = realtime_sdp::parse_offer("v=0\no=x\ns=call\nm=audio 5004 RTP 0");
    assert(r2.ok && r2.media_sections == 1 && r2.has_audio && !r2.has_video);
    // diagnostic coverage
    assert(realtime_sdp::sdp_diagnostic(0) == "ok");
    assert(realtime_sdp::sdp_diagnostic(1) == "invalid_sdp_version_or_line");
    assert(realtime_sdp::sdp_diagnostic(2) == "missing_required_sdp_origin_or_session");
    assert(realtime_sdp::sdp_diagnostic(3) == "sdp_contains_no_media_sections");
    assert(realtime_sdp::sdp_diagnostic(99) == "unknown_sdp_error");
    assert(realtime_sdp::sdp_diagnostic(-1) == "unknown_sdp_error");
    // edge coverage
    let e4 = realtime_sdp::parse_offer("v=0");
    assert(!e4.ok && e4.rc == 1);
    let e5 = realtime_sdp::parse_offer("v=0\nbadline\no=x\ns=-\nm=audio 9 RTP 0");
    assert(!e5.ok && e5.rc == 1);
    print("E2E OK");
}
