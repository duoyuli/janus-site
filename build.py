#!/usr/bin/env python3
"""生成 Janus 官网：src/index.html 是模板，i18n/<lang>.json 是文案。

模板里的 {{key}} 换成对应语言的文案。两种语言的键必须一致，模板用到的键都要有，
文案里多出来的键也算错，避免改了模板忘了删文案。输出到 dist/：英文在根目录，
中文在 dist/zh/。
"""

import hashlib
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
DIST = ROOT / "dist"
LANGS = {"en": "", "zh": "zh/"}  # 语言 -> 相对站点根目录的路径
KEY = re.compile(r"\{\{([a-zA-Z0-9_.-]+)\}\}")


def load(lang: str) -> dict[str, str]:
    data = json.loads((ROOT / "i18n" / f"{lang}.json").read_text("utf-8"))
    return {k: v for k, v in data.items() if not k.startswith("//")}


def main() -> int:
    template = (SRC / "index.html").read_text("utf-8")
    # build.* 由脚本填：静态文件的版本号，内容变了才变，浏览器缓存随之失效
    digest = hashlib.sha256(b"".join((SRC / n).read_bytes() for n in ("style.css", "site.js")))
    generated = {"build.v": digest.hexdigest()[:10]}
    used = set(KEY.findall(template)) - generated.keys()
    texts = {lang: load(lang) | generated for lang in LANGS}

    errors = []
    for lang, t in texts.items():
        for k in sorted(used - t.keys()):
            errors.append(f"{lang}.json 缺少 {k}")
        for k in sorted(t.keys() - used - generated.keys()):
            errors.append(f"{lang}.json 多出 {k}（模板没用到）")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1

    if DIST.exists():
        shutil.rmtree(DIST)
    shutil.copytree(ROOT / "assets", DIST / "assets")
    for name in ("style.css", "site.js"):
        shutil.copy(SRC / name, DIST / "assets" / name)

    for lang, prefix in LANGS.items():
        page = KEY.sub(lambda m: texts[lang][m.group(1)], template)
        out = DIST / prefix / "index.html"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(page, "utf-8")
        print(f"dist/{prefix}index.html")
    return 0


if __name__ == "__main__":
    sys.exit(main())
