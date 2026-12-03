"""Verify a rendered trail and its inspectable XML using only Python's standard library."""

from html.parser import HTMLParser
from pathlib import Path
import sys
import xml.etree.ElementTree as ET


class TrailPage(HTMLParser):
    def __init__(self):
        super().__init__()
        self.stack = []
        self.ids = set()
        self.packing_links = []
        self.gear_links = []
        self.packing_labels = []
        self.lights = []
        self.text = []

    def handle_starttag(self, tag, attrs):
        attr = dict(attrs)
        if attr.get("id"):
            assert attr["id"] not in self.ids, "Duplicate HTML anchor"
            self.ids.add(attr["id"])
        if tag == "a":
            parents = [item[1] for item in self.stack]
            if attr.get("class") == "gear":
                self.gear_links.append(attr["href"])
            if any(item.get("class") == "packing" for item in parents):
                self.packing_links.append(attr["href"])
        if tag == "span" and attr.get("class") == "light":
            self.lights.append(self.text[-1].strip())
        if tag not in {"meta", "link", "br", "img", "hr"}:
            self.stack.append((tag, attr))

    def handle_endtag(self, tag):
        if self.stack and self.stack[-1][0] == tag:
            self.stack.pop()

    def handle_data(self, data):
        if data.strip():
            self.text.append(data)
            if self.stack and self.stack[-1][0] == "a" and any(
                attr.get("class") == "packing" for _, attr in self.stack
            ):
                self.packing_labels.append(data.strip())


html, xml, route = sys.argv[1:]
page = TrailPage()
page.feed(Path(html).read_text())
tree = ET.parse(xml)
ns = {"t": "urn:xao:trail", "a": "urn:xao:archive"}
items = tree.findall("./packing-list/item")
flags = tree.findall(".//t:stop[@light-required='yes']", ns)
if route == "tunnel-loop":
    assert {item.attrib["id"]: [use.attrib["stop"] for use in item] for item in items} == {
        "pack-lamp": ["east-tunnel", "west-tunnel"], "pack-water": ["quarry-bench"]}
    assert len(items) == 2
    assert [stop.attrib["id"] for stop in flags] == ["east-tunnel", "west-tunnel"]
    foreign = tree.find(".//a:gear", ns)
    assert foreign is not None and "checklist-ref" not in foreign.attrib
    assert "Rail cart" not in page.text
    assert page.gear_links == ["#pack-lamp", "#pack-lamp", "#pack-water"]
    assert page.packing_links == ["#east-tunnel", "#west-tunnel", "#quarry-bench"]
    assert page.packing_labels == ["East Tunnel", "West Tunnel", "Quarry Bench"]
    assert page.lights == ["East Tunnel", "West Tunnel"]
    assert all(link[1:] in page.ids for link in page.packing_links + page.gear_links)
else:
    assert not items and not flags and not page.lights and not page.gear_links and not page.packing_links
    assert "No equipment listed for this trail." in page.text
