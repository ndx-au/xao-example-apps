"""Compare a live reading view with its inspected XML using the standard library."""

from html.parser import HTMLParser
from pathlib import Path
import sys
from urllib.parse import urlsplit, parse_qs
from xml.etree import ElementTree as ET


class ExamplePage(HTMLParser):
    def __init__(self):
        super().__init__()
        self.structure = set()
        self.tags = []
        self.links = {}
        self.code = []
        self.in_code = False
        self.published = None
        self.in_result = False
        self.emphasis = None
        self.in_strong = False
        self.inspection_link = False

    def handle_starttag(self, tag, attributes):
        self.tags.append(tag)
        attrs = dict(attributes)
        classes = attrs.get("class", "").split()
        self.structure.update((tag, value) for value in classes)
        if tag == "a":
            href = attrs.get("href", "")
            self.inspection_link |= href == "/xml/example"
            url = urlsplit(href)
            if url.path == "/" and url.fragment == "example":
                self.links[parse_qs(url.query)["theme"][0]] = attrs.get("aria-current")
        if tag == "code":
            self.code.append("")
            self.in_code = True
        if tag == "div" and "published" in classes:
            self.published = ""
            self.in_result = True
        if tag == "strong" and self.in_result:
            self.emphasis = ""
            self.in_strong = True

    def handle_endtag(self, tag):
        if tag == "code":
            self.in_code = False
        if tag == "div":
            self.in_result = False
        if tag == "strong":
            self.in_strong = False

    def handle_data(self, data):
        if self.in_code:
            self.code[-1] += data
        if self.in_result:
            self.published += data
        if self.in_strong:
            self.emphasis += data


def tree(node):
    return (node.tag, node.attrib, node.text, node.tail, [tree(child) for child in node])


def check(view, html_path, xml_path, source_path):
    page = ExamplePage()
    page.feed(Path(html_path).read_text())
    example = ET.parse(xml_path).getroot()
    ns = {"cm": "http://commonmark.org/xml/1.0"}
    parsed = example.find("cm:document", ns)
    markdown = Path(source_path).read_text()
    assert example.tag == "example" and [child.tag for child in example] == ["markdown", parsed.tag]
    assert example.findtext("markdown") == markdown and markdown.strip() in page.code
    xml_code = next(code for code in page.code if code.startswith("<?xml"))
    assert tree(ET.fromstring(xml_code)) == tree(parsed)
    assert page.published == "".join(parsed.itertext())
    assert page.emphasis == "".join(parsed.find(".//cm:strong", ns).itertext())
    tags = {"atlas": "dl", "folio": "article", "console": "div", "reader": "div", "handbook": "table"}
    assert (tags[view], view + "-example") in page.structure, f"Missing {view} structure"
    structures = {"atlas": ("dt", 3), "folio": ("aside", 1), "console": ("details", 3),
                  "reader": ("figcaption", 2), "handbook": ("th", 3)}
    tag, count = structures[view]
    assert page.tags.count(tag) == count, f"Missing {view} structure"
    assert page.inspection_link and set(page.links) == set(tags)
    assert [key for key, current in page.links.items() if current == "true"] == [view]


if __name__ == "__main__":
    check(*sys.argv[1:])
