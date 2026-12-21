import std;
import doc_dtd from "..";
fn main() {
    let src = "<?xml version='1.0'?><!DOCTYPE feed [<!--c--><!ELEMENT feed (title,(item|entry)*)><!ELEMENT title (#PCDATA)><!ENTITY logo 'a&amp;b'>]><feed><title>茶&amp;水</title></feed>";
    var out: doc_dtd::Declaration[>..] = []; var off = 0;
    assert(doc_dtd::read_declarations(src, 4, out, off) == 0 && out.len == 3 && src[out[0].body..out[0].stop] == "(title,(item|entry)*)" && out[2].kind == 2 && src[out[2].body..out[2].stop] == "a&amp;b");
    assert(doc_dtd::dtd_diagnostic(doc_dtd::read_declarations("<!DOCTYPE a SYSTEM 'file'><a/>", 2, out, off)) == "unsupported DTD construct");
    assert(doc_dtd::read_declarations("<!DOCTYPE a><a></b>", 2, out, off) == 2 && off == 15);
    assert(doc_dtd::read_declarations("<!DOCTYPE a [<!ELEMENT a (x|b,c)>]><a/>", 2, out, off) == 1);
    assert(doc_dtd::read_declarations("", 2, out, off) == 1 && out.len == 3);
    var d2: doc_dtd::Declaration[>..] = [];
    assert(doc_dtd::read_declarations("<?xml version='1.0'?><!DOCTYPE a [<!ELEMENT a (#PCDATA)>]><!--c--><?pi x?><a k='1' m='2'>&#x41;&#65;<![CDATA[😀]]></a>", 4, d2, off) == 0);
    assert(doc_dtd::read_declarations("<!DOCTYPE a><a>&bad;</a>", 4, d2, off) == 4);
    assert(doc_dtd::read_declarations("<!DOCTYPE a><a>\xff</a>", 4, d2, off) != 0);
    for rc in 10 { assert(doc_dtd::dtd_diagnostic(rc).len > 0); }
    assert(doc_dtd::decl_name(src, out[0]) == "feed" && doc_dtd::decl_body(src, out[0]) == "(title,(item|entry)*)");
    assert(doc_dtd::find_declaration(src, out, 1, "title") == 1);
    assert(doc_dtd::find_declaration(src, out, 2, "logo") == 2);
    assert(doc_dtd::find_declaration(src, out, 1, "missing") == -1);
    assert(doc_dtd::count_by_kind(out, 1) == 2 && doc_dtd::count_by_kind(out, 2) == 1);
    assert(doc_dtd::is_valid_dtd(src, 4) && !doc_dtd::is_valid_dtd("<!DOCTYPE a><a></b>", 2));
    var other: doc_dtd::Declaration[>..] = []; assert(doc_dtd::read_declarations(src, 4, other, off) == 0 && other[1].name == out[1].name); print("E2E OK");
}
