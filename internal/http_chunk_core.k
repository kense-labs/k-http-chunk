namespace http_chunk_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn hex_val(b: u8) -> i64 {
    if b >= 48 && b <= 57 { return (b - 48) as i64; }
    if b >= 65 && b <= 70 { return (b - 55) as i64; }
    if b >= 97 && b <= 102 { return (b - 87) as i64; }
    return -1;
}

inline fn find_crlf(s: const u8[:], from: i64) -> i64 {
    var i = from;
    while i + 1 < s.len {
        if _k_at(s[..], i) == 13 && _k_at(s[..], i + 1) == 10 { return i; }
        i += 1;
    }
    return -1;
}

// Parse hex chunk size before optional ";ext=...". Returns -1 if malformed.
inline fn parse_chunk_size(line: const u8[:]) -> i64 {
    if line.len == 0 { return -1; }
    var v:      i64 = 0;
    var digits: i64 = 0;
    for i in line.len {
        let c = line[i];
        if c == 59 { break; } // ';' chunk extension
        let d = hex_val(c);
        if d < 0 { return -1; }
        v = v * 16 + d;
        if v > 16777216 { return -1; }
        digits += 1;
    }
    if digits == 0 { return -1; }
    return v;
}
