#!/usr/bin/env python3
"""Re-check the source record on every question.

For each question in assets/questions/*.json this fetches verified.page, looks for
verified.quote in the page text, and reports any question whose passage is no
longer on its page. The page is read as the MicrosoftDocs markdown when the
article lives in the azure-docs repo, and as the rendered Learn page otherwise.

    python3 tool/verify_sources.py [--app .] [--offline]

Exit 0 when every passage is found, 1 otherwise. --offline checks only the shape
of the record, which is what CI runs.
"""
import argparse
import glob
import html
import json
import os
import re
import sys
import urllib.request

UA = {'User-Agent': 'Mozilla/5.0 (compatible; roidnet-source-check)'}


def norm(s):
    s = (s.replace('\u2019', "'").replace('\u2018', "'").replace('\u201c', '"')
          .replace('\u201d', '"').replace('\u2014', '-').replace('\u2013', '-'))
    s = s.replace('`', '')
    s = re.sub(r'[*_#>\[\]|]', ' ', s)
    s = re.sub(r'\s+', ' ', s)
    s = re.sub(r'\s+([,.;:])', r'\1', s)
    return s.strip().lower()


def fetch(url):
    raw = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=40).read().decode('utf-8', 'ignore')
    i = raw.find('<div class="content">')
    body = raw[i:] if i > 0 else raw
    body = re.sub(r'<(script|style)[^>]*>.*?</\1>', '', body, flags=re.S)
    return html.unescape(re.sub(r'<[^>]+>', ' ', body))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--app', default='.')
    ap.add_argument('--offline', action='store_true')
    args = ap.parse_args()
    files = [f for f in sorted(glob.glob(os.path.join(args.app, 'assets/questions/*.json')))
             if not f.endswith('manifest.json')]
    cache, missing, checked = {}, [], 0
    for f in files:
        for q in json.load(open(f))['questions']:
            v = q.get('verified') or {}
            page, quote = v.get('page', ''), v.get('quote', '')
            if not page.startswith('https://') or len(quote) < 40 or not v.get('on'):
                missing.append((q['id'], 'incomplete record'))
                continue
            checked += 1
            if args.offline:
                continue
            if page not in cache:
                try:
                    cache[page] = norm(fetch(page))
                except Exception as exc:  # a page that cannot be read is a finding
                    cache[page] = ''
                    print('FETCH FAILED %s (%s)' % (page, exc))
            if norm(quote) not in cache[page]:
                missing.append((q['id'], 'passage not on page'))
    print('checked %d questions, %d problems' % (checked, len(missing)))
    for qid, why in missing:
        print('  %s: %s' % (qid, why))
    return 1 if missing else 0


if __name__ == '__main__':
    sys.exit(main())
