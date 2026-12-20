import std;
import http_chunk from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let wires = [
        "0\r\n\r\n",
        "2\r\nhi\r\n0\r\n\r\n",
        "2\r\nab\r\n3\r\ncde\r\n0\r\n\r\nTAIL",
        "2\r\nhi\r\n",
        "2\r\nhiXX0\r\n\r\n",
        "g\r\n\r\n",
    ];
    let lens = [0, 2, 5, -1, -1, -1];
    for wi in 6 {
        for lim in 7 {
            var out = str("keep");
            let r = http_chunk::decode_chunk(wires[wi], lim, out);
            let exp = lens[wi] >= 0 && lens[wi] <= lim;
            let post = if exp {
                r.rc == 0 && out.len == lens[wi] && r.consumed <= wires[wi].len
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
