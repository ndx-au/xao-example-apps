"""Exercise the rendered form with an HTTP client that executes no JavaScript."""
from html.parser import HTMLParser
from pathlib import Path
import sqlite3
import sys
from urllib.error import HTTPError
from urllib.parse import parse_qs, urlencode, urlsplit
from urllib.request import urlopen


class Page(HTMLParser):
    def __init__(self, markup):
        super().__init__()
        self.tags = []
        self.feed(markup)

    def handle_starttag(self, tag, attrs):
        self.tags.append((tag, dict(attrs)))

    def elements(self, tag):
        return [attrs for name, attrs in self.tags if name == tag]

    def drafts(self):
        return [a['href'] for a in self.elements('a') if a['href'].startswith('mailto:')]


def request(fields=None, expected=200, path='/'):
    data = None if fields is None else urlencode(fields).encode()
    try:
        response = urlopen(sys.argv[1] + path, data=data, timeout=15)
    except HTTPError as error:
        response = error
    with response:
        assert response.status == expected, (response.status, response.read())
        return Page(response.read().decode())


database = Path(__file__).resolve().parents[1] / 'data/topics.sqlite'
before = database.read_bytes()
form = request()
assert form.elements('form')[0]['method'].lower() == 'post'
assert form.elements('textarea')[0]['name'] == 'message'
assert {'documentation', 'project'} <= {o['value'] for o in form.elements('input') if o['name'] == 'topic'}
body = 'Tea & biscuits? ☕\r\nRésumé + 100%\r\nBcc: example@example.org'
for topic, mailbox, label in [('documentation', 'docs@example.org', 'Documentation'),
                              ('project', 'project@example.org', 'Project enquiries')]:
    draft, = request({'topic': topic, 'message': body, 'to': 'extra@example.org',
                      'bcc': 'hidden@example.org', 'subject': 'override'}).drafts()
    parts = urlsplit(draft)
    assert (parts.scheme, parts.path, parts.fragment) == ('mailto', mailbox, '')
    assert parse_qs(parts.query, strict_parsing=True) == {'subject': [label], 'body': [body]}
assert not request({'topic': 'unknown', 'message': body}, 422).drafts()
assert not request({'topic': 'project', 'message': ' '}, 422).drafts()
assert not request().drafts()
request(expected=404, path='/no-such-route')
assert database.read_bytes() == before
with sqlite3.connect(database) as db:
    assert db.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall() == [('topics',)]
print('PASS: directory topics, exact decoded recipients and bodies, unknown topics, extra headers, private storage and request isolation')
