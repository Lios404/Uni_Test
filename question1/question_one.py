import json
from collections import Counter

def def_word_cnt(text):
    return dict(Counter(text.split()))

def write_file(i, text):
    with open(f"result_{i}.json","w") as f:
        json.dump(def_word_cnt(text), f, indent=2)

text = "hello world hello"

list(map(lambda i: write_file(i, text), range(1,101)))