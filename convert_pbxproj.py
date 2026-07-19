#!/usr/bin/env python3
"""NeXTSTEP plist .pbxproj → JSON pbxproj (Xcode 16+)."""
import json, re, sys

TOKEN_RE = re.compile(r"""
    "(?:[^"\\]|\\.)*"           # quoted string
  | /\*.*?\*/                  # block comment
  | //[^\n]*                   # line comment
  | [{}();=]                   # single-char tokens
  | [^\s"{}();=\[\]/,]+         # bare word
""", re.VERBOSE)

def tokenize(text):
    return [m.group(0) for m in TOKEN_RE.finditer(text) if not m.group(0).startswith('/')]

class Parser:
    def __init__(self, tokens): self.t, self.i = tokens, 0
    def peek(self): return self.t[self.i] if self.i < len(self.t) else None
    def eat(self): self.i += 1

    def parse_value(self):
        tk = self.peek()
        if tk is None: return None
        if tk == '{': return self.parse_dict()
        if tk == '(': return self.parse_list()
        return self.parse_atom()

    def parse_atom(self):
        tk = self.t[self.i]; self.i += 1
        if tk.startswith('"') and tk.endswith('"'):
            return tk[1:-1]
        if tk.lower() == 'yes': return True
        if tk.lower() == 'no': return False
        try: return int(tk)
        except: pass
        try: return float(tk)
        except: pass
        return tk

    def parse_list(self):
        self.i += 1  # skip '('
        items = []
        while self.i < len(self.t) and self.t[self.i] != ')':
            if self.t[self.i] == ',':
                self.i += 1
                continue
            items.append(self.parse_value())
        self.i += 1  # skip ')'
        return items

    def parse_dict(self):
        self.i += 1  # skip '{'
        d = {}
        while self.i < len(self.t) and self.t[self.i] != '}':
            key = self.parse_atom()
            assert self.t[self.i] == '=', f"expected = got {self.t[self.i]}"
            self.i += 1
            val = self.parse_value()
            assert self.t[self.i] == ';', f"expected ; got {self.t[self.i]}"
            self.i += 1
            d[key] = val
        self.i += 1  # skip '}'
        return d

text = open(sys.argv[1]).read()
# strip header comment line
if text.startswith('//'):
    text = text.split('\n', 1)[1]
tokens = tokenize(text)
result = Parser(tokens).parse_dict()
# archiveVersion stays string
if 'archiveVersion' in result:
    result['archiveVersion'] = str(result['archiveVersion'])
print(json.dumps(result, indent=2, ensure_ascii=False))
