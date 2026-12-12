import std;
import doc_dtd from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for depth in 5 { for limit in 5 { for dup in [true, false] { for mismatch in [true, false] {
        var src = str("<!DOCTYPE r [<!ELEMENT r "); let first = src.len;
        for i in depth { src.push(40); } src.append(if depth == 0 { "EMPTY" } else { "x" }); for i in depth { src.push(41); } let end = src.len;
        src.append("><!ELEMENT "); let key = src.len; src.append(if dup { "r" } else { "x" }); src.append(" ANY>]>"); let root = src.len; src.append(if mismatch { "<a/>" } else { "<r/>" });
        var out: doc_dtd::Declaration[>..] = []; var off = 0; let rc = doc_dtd::read_declarations(src, limit, out, off);
        let valid = depth <= limit && limit > 0 && !dup && !mismatch;
        let ok = if valid { out.len == 2 && out[0].body == first && out[0].stop == end && out[1].name == key } else { out.len == 0 && (if depth > limit { rc == 5 && off == first + limit } else if dup { rc == 6 && off == key } else if limit == 0 { rc == 5 } else { rc == 8 && off == root }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
}
