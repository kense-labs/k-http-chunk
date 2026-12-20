import std;
import http_chunk from "..";

fn main() {
    // 01: multi-chunk body with extension, trailer, and pipelined next request preserved
    let wire = "5;ext=1\r\nHello\r\n6\r\n World\r\n0\r\nX-Sum: ok\r\n\r\nGET /next";
    var body: u8[>..] = [];
    let r = http_chunk::decode_chunk(wire, 64, body);
    assert(r.ok && r.chunks == 2 && body[..] == "Hello World");
    assert(wire[r.consumed..] == "GET /next");

    // 02: diagnostics on truncation, invalid hex, and budget overflow (body untouched)
    var keep = str("keep");
    let e1 = http_chunk::decode_chunk("5\r\nHel", 64, keep);
    assert(!e1.ok && e1.rc == 1 && http_chunk::chunk_diagnostic(e1.rc) == "truncated_chunk_stream" && keep[..] == "keep");
    let e2 = http_chunk::decode_chunk("Z\r\n", 64, keep);
    assert(!e2.ok && e2.rc == 2 && http_chunk::chunk_diagnostic(e2.rc) == "invalid_chunk_size_or_crlf");
    let e3 = http_chunk::decode_chunk("5\r\nHello\r\n0\r\n\r\n", 4, keep);
    assert(!e3.ok && e3.rc == 3 && http_chunk::chunk_diagnostic(e3.rc) == "body_limit_exceeded" && keep[..] == "keep");

    // 03: empty body exact budget=0
    var empty = str("x");
    let r0 = http_chunk::decode_chunk("0\r\n\r\n", 0, empty);
    assert(r0.ok && r0.body_len == 0 && empty.len == 0);
    print("E2E OK");
}
