namespace doc_dtd;
import std;
import .internal.markup;
import .internal.text_utf8;
struct Declaration { kind: i64, name: i64, end_name: i64, body: i64, stop: i64 }
inline fn dtd_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "duplicate declaration"; } if rc == 7 { return "unsupported DTD construct"; } if rc == 8 { return "doctype root mismatch"; } return markup::message(rc); }
inline fn spaces(s: const u8[:], p: i64&) -> bool { let a = p; markup::skip(s, p); return p > a; }
inline fn take(s: const u8[:], p: i64&, token: const u8[:]) -> bool { if !starts_with(s[p..], token) { return false; } p += token.len; return true; }
inline fn occurrence(s: const u8[:], p: i64&) { if p < s.len && (s[p] == 63 || s[p] == 43 || s[p] == 42) { p += 1; } }
recursive fn group(s: const u8[:], p: i64&, budget: i64, top: bool) -> i64 {
    if budget <= 0 { return 5; } if !take(s, p, "(") { return 1; } markup::skip(s, p);
    if top && take(s, p, "#PCDATA") {
        markup::skip(s, p); var mixed = false;
        while take(s, p, "|") { mixed = true; markup::skip(s, p); if !markup::read_name(s, p) { return 1; } markup::skip(s, p); }
        if !take(s, p, ")") { return 1; } if !take(s, p, "*") && mixed { return 1; } return 0;
    }
    var sep: u8 = 0;
    loop {
        if p < s.len && s[p] == 40 { let rc = group(s, p, budget - 1, false); if rc != 0 { return rc; } }
        else { if !markup::read_name(s, p) { return 1; } occurrence(s, p); }
        markup::skip(s, p); if take(s, p, ")") { break; }
        if p >= s.len || (s[p] != 44 && s[p] != 124) || (sep != 0 && s[p] != sep) { return 1; }
        sep = s[p]; p += 1; markup::skip(s, p);
    }
    occurrence(s, p); return 0;
}
// Declaration kind 1 ELEMENT, 2 internal general ENTITY. Return original spans, never expand entities.
fn read_declarations(s: const u8[:], limit: i64, out: Declaration[>..]&, offset: i64&) -> i64 {
    offset = 0; if !text_utf8::valid(s) { return 4; } for c, i in s { if c < 32 && !markup::space(c) { offset = i; return 4; } }
    markup::skip(s, offset);
    if take(s, offset, "<?xml ") { while offset < s.len && !starts_with(s[offset..], "?>") { offset += 1; } if !take(s, offset, "?>") { return 1; } markup::skip(s, offset); }
    if !take(s, offset, "<!DOCTYPE") || !spaces(s, offset) { return 1; } let root = offset; if !markup::read_name(s, offset) { return 1; } let name = s[root..offset]; markup::skip(s, offset);
    var pending: Declaration[>..] = []; var scratch = str("");
    if take(s, offset, "[") {
        loop {
            markup::skip(s, offset); if take(s, offset, "]") { break; }
            if take(s, offset, "<!--") { while offset < s.len && !starts_with(s[offset..], "--") { offset += 1; } if !take(s, offset, "-->") { return 1; } continue; }
            var kind = 1; if take(s, offset, "<!ENTITY") { kind = 2; } else if !take(s, offset, "<!ELEMENT") { return 7; }
            if !spaces(s, offset) { return 1; } let key = offset; if !markup::read_name(s, offset) { return 1; } let end = offset;
            for d in pending { if d.kind == kind && s[d.name..d.end_name] == s[key..end] { offset = key; return 6; } }
            if !spaces(s, offset) { return 1; } var body = offset; var stop = offset;
            if kind == 1 {
                if !take(s, offset, "EMPTY") && !take(s, offset, "ANY") {
                    let rc = group(s, offset, if limit > 128 { 128 } else { limit }, true); if rc != 0 { return rc; }
                }
                stop = offset;
            } else {
                if offset >= s.len || (s[offset] != 39 && s[offset] != 34) { return 7; }
                let quote = s[offset]; offset += 1; body = offset;
                while offset < s.len && s[offset] != quote { if s[offset] == 37 || s[offset] == 60 { return 7; } offset += 1; }
                if offset == s.len { return 1; } stop = offset; var cursor = body; scratch.clear();
                if !markup::decode(s, cursor, quote, scratch) { offset = cursor; return 4; } offset += 1;
            }
            markup::skip(s, offset); if !take(s, offset, ">") { return 1; }
            pending.push(Declaration { kind: kind, name: key, end_name: end, body: body, stop: stop });
        }
        markup::skip(s, offset);
    }
    if !take(s, offset, ">") { return 7; }
    let base = offset; let doc = s[base..];
    var nodes: markup::Node[>..] = []; var attrs: markup::Attr[>..] = []; var events: markup::Event[>..] = []; var data = str(""); var pos = 0;
    let err = markup::parse(doc, limit, nodes, attrs, events, data, pos); offset = base + pos; if err != 0 { return err; }
    if markup::name(doc, nodes[0]) != name { offset = base + nodes[0].start; return 8; }
    out.append(pending); return 0;
}
inline fn decl_name(s: const u8[:], d: Declaration) -> const u8[:] {
    return if d.name >= 0 && d.name <= d.end_name && d.end_name <= s.len { s[d.name..d.end_name] } else { "" };
}
inline fn decl_body(s: const u8[:], d: Declaration) -> const u8[:] {
    return if d.body >= 0 && d.body <= d.stop && d.stop <= s.len { s[d.body..d.stop] } else { "" };
}
inline fn find_declaration(s: const u8[:], decls: const Declaration[:], kind: i64, name: const u8[:]) -> i64 {
    for d, i in decls {
        if (kind == 0 || d.kind == kind) && decl_name(s, d) == name { return i; }
    }
    return -1;
}
inline fn count_by_kind(decls: const Declaration[:], kind: i64) -> i64 {
    var n = 0;
    for d in decls { if d.kind == kind { n += 1; } }
    return n;
}
inline fn is_valid_dtd(s: const u8[:], limit: i64) -> bool {
    var out: Declaration[>..] = []; var off = 0;
    return read_declarations(s, limit, out, off) == 0;
}
