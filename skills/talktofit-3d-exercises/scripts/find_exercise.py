#!/usr/bin/env python3
"""Find TalktoFit exercises by name: find_exercise.py <catalog.json> <query> [query...]"""
import difflib, json, sys

def search(catalog, query, n=5):
    q = query.lower()
    words = q.split()
    def score(e):
        name = e["name"].lower()
        hits = sum(w in name or w in e["id"] for w in words) / len(words)
        return hits + difflib.SequenceMatcher(None, q, name).ratio() * 0.5
    return sorted(catalog, key=score, reverse=True)[:n]

if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    catalog = json.load(open(sys.argv[1], encoding="utf-8"))
    for query in sys.argv[2:]:
        print(f"# {query}")
        for e in search(catalog, query):
            print(f"  {e['id']:40} {e['name']}")
