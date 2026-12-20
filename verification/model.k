import std;
import realtime_sdp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let cases = [
        "v=0\no=1\ns=-\nm=audio 9 RTP 0",
        "v=0\no=1\ns=-\nm=audio 9 RTP 0\nm=video 9 RTP 96\na=ice-ufrag:u",
        "v=0\no=1\ns=-",
        "v=1\no=1\ns=-\nm=audio 9 RTP 0",
        "v=0\ns=-\nm=audio 9 RTP 0",
        "v=0\no=1\nm=audio 9 RTP 0",
        "badline",
    ];
    let exp_ok = [true, true, false, false, false, false, false];
    let mcnt = [1, 2, 0, 0, 0, 0, 0];
    for i in 7 {
        let r = realtime_sdp::parse_offer(cases[i]);
        let post = if exp_ok[i] {
            r.rc == 0 && r.media_sections == mcnt[i]
        } else {
            r.rc != 0 && r.media_sections == 0
        };
        law(i, exp_ok[i], r.ok, post);
    }
}
