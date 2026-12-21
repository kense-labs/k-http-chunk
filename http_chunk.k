namespace http_chunk;
import std;
import .internal.http_chunk_core;

struct ChunkResult {
    ok:       bool = false,
    rc:       i64  = 0,
    consumed: i64  = 0,
    body_len: i64  = 0,
    chunks:   i64  = 0,
}

inline fn chunk_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_chunk_stream"; }
    if rc == 2 { return "invalid_chunk_size_or_crlf"; }
    if rc == 3 { return "body_limit_exceeded"; }
    return "unknown_chunk_error";
}

fn decode_chunk(wire: const u8[:], max_body: i64, body_out: u8[>..]&) -> ChunkResult {
    if max_body < 0 {
        return ChunkResult { ok: false, rc: 3, .. };
    }
    var tmp:    u8[>..] = [];
    var pos:    i64     = 0;
    var chunks: i64     = 0;

    loop {
        let line_end = http_chunk_core::find_crlf(wire, pos);
        if line_end < 0 {
            return ChunkResult { ok: false, rc: 1, .. };
        }
        let sz = http_chunk_core::parse_chunk_size(http_chunk_core::_k_sub(wire[..], pos, line_end));
        if sz < 0 {
            return ChunkResult { ok: false, rc: 2, .. };
        }
        pos = line_end + 2;
        if sz == 0 {
            // consume optional trailer lines until blank CRLF
            loop {
                let tend = http_chunk_core::find_crlf(wire, pos);
                if tend < 0 {
                    return ChunkResult { ok: false, rc: 1, .. };
                }
                if tend == pos {
                    pos = tend + 2;
                    break;
                }
                pos = tend + 2;
            }
            body_out.clear();
            body_out.append(tmp[..]);
            return ChunkResult { ok: true, rc: 0, consumed: pos, body_len: body_out.len, chunks: chunks };
        }
        if tmp.len + sz > max_body {
            return ChunkResult { ok: false, rc: 3, .. };
        }
        if pos + sz + 2 > wire.len {
            return ChunkResult { ok: false, rc: 1, .. };
        }
        if http_chunk_core::_k_at(wire[..], pos + sz) != 13 || http_chunk_core::_k_at(wire[..], pos + sz + 1) != 10 {
            return ChunkResult { ok: false, rc: 2, .. };
        }
        tmp.append(http_chunk_core::_k_sub(wire[..], pos, pos + sz));
        pos += sz + 2;
        chunks += 1;
    }
}
