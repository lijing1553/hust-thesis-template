#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""合并 Word 前置页 PDF 与 LaTeX 正文 PDF，并保留书签与内部链接。

默认路径（相对模板根目录）：
  前置页：frontmatter/frontmatter.pdf
  正文：  main_word.pdf
  输出：  output/thesis.pdf

常用用法：
  python scripts/merge_pdf.py
  python scripts/merge_pdf.py --front-pages 4
  python scripts/merge_pdf.py --body main.pdf --body-skip 4
  python scripts/merge_pdf.py --front frontmatter/frontmatter.pdf \
      --body main_word.pdf --output output/thesis.pdf

依赖：PyMuPDF（pip install pymupdf）。
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Iterable, Optional, Sequence, Tuple

try:
    import fitz  # PyMuPDF
except ImportError as exc:  # pragma: no cover
    raise SystemExit(
        "缺少依赖 PyMuPDF。请先安装：\n  pip install pymupdf\n"
        "或使用 TeX Live/Anaconda 中已安装的同名包。"
    ) from exc

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_FRONT = ROOT / "frontmatter" / "frontmatter.pdf"
DEFAULT_BODY = ROOT / "main_word.pdf"
DEFAULT_OUT = ROOT / "output" / "thesis.pdf"


def _print_page_hint(path: Path, name: str) -> None:
    if path.exists():
        return
    print(f"错误：未找到{name} PDF：{path}", file=sys.stderr)
    if name == "前置页":
        print("请先填写 frontmatter/frontmatter.docx，然后导出为 frontmatter/frontmatter.pdf；", file=sys.stderr)
        print("Windows 下可运行：powershell -ExecutionPolicy Bypass -File scripts\\export_frontmatter.ps1", file=sys.stderr)
    else:
        print("请先运行：latexmk main_word.tex", file=sys.stderr)
    print("可用 --front / --body 指定其他路径。", file=sys.stderr)
    sys.exit(1)


def _resolve_dest(link: dict, names: dict) -> Tuple[Optional[int], object]:
    """返回链接目标页（0 基）与目标坐标，尽量解析命名目标。"""
    named = link.get("nameddest")
    if named and named in names:
        dest = names[named]
        return dest.get("page"), dest.get("to") or (0, 0)
    return link.get("page"), link.get("to") or (0, 0)


def _copy_link(dst_page, link: dict, names: dict, *, offset: int, skip: int, page_limit: int) -> bool:
    """复制单个链接到目标页；内部链接的目标页会按 offset/skip 平移。"""
    kind = link.get("kind")
    from_rect = link["from"]
    if kind == fitz.LINK_URI:
        dst_page.insert_link({"kind": fitz.LINK_URI, "from": from_rect, "uri": link.get("uri", "")})
        return True
    if kind == fitz.LINK_LAUNCH:
        dst_page.insert_link({"kind": fitz.LINK_LAUNCH, "from": from_rect, "file": link.get("file", "")})
        return True
    if kind not in (fitz.LINK_GOTO, fitz.LINK_NAMED):
        return False

    dest_page, dest_to = _resolve_dest(link, names)
    if dest_page is None:
        return False
    dest_page = int(dest_page)
    if dest_page < skip or dest_page >= page_limit:
        return False
    new_page = offset + (dest_page - skip)
    if new_page < 0:
        return False
    dst_page.insert_link(
        {
            "kind": fitz.LINK_GOTO,
            "from": from_rect,
            "page": new_page,
            "to": fitz.Point(dest_to),
            "zoom": link.get("zoom", 0),
        }
    )
    return True


def _shift_toc(toc: Sequence[Sequence], *, offset: int, skip: int, body_pages: int) -> list:
    result = []
    for level, title, page in toc:
        new_page = offset + (page - skip)
        if page > skip and page <= body_pages and new_page > 0:
            result.append([level, title, new_page])
    return result


def merge(front_path: Path, body_path: Path, out_path: Path, *, front_pages: Optional[int], body_skip: int) -> dict:
    _print_page_hint(front_path, "前置页")
    _print_page_hint(body_path, "正文")
    if front_path.resolve() == out_path.resolve():
        raise SystemExit("输出文件不能与前置页 PDF 相同。")
    if body_path.resolve() == out_path.resolve():
        raise SystemExit("输出文件不能与正文 PDF 相同。")

    front = fitz.open(str(front_path))
    body = fitz.open(str(body_path))
    try:
        front_count = front.page_count
        body_count = body.page_count
        if front_pages is not None:
            if front_pages < 1 or front_pages > front_count:
                raise SystemExit(f"--front-pages 必须在 1 到 {front_count} 之间。")
            front_count = front_pages
        if body_skip < 0 or body_skip >= body_count:
            raise SystemExit(f"--body-skip 必须在 0 到 {body_count - 1} 之间。")

        out = fitz.open()
        out.insert_pdf(front, from_page=0, to_page=front_count - 1, links=0, annots=1, widgets=0)
        out.insert_pdf(body, from_page=body_skip, to_page=body_count - 1, links=0, annots=1, widgets=0)

        link_count = 0
        front_names = front.resolve_names()
        for j in range(front_count):
            for link in front[j].get_links():
                if _copy_link(out[j], link, front_names, offset=0, skip=0, page_limit=front_count):
                    link_count += 1

        body_names = body.resolve_names()
        offset = front_count - body_skip
        for j in range(body_skip, body_count):
            dst_page = out[front_count + (j - body_skip)]
            for link in body[j].get_links():
                if _copy_link(dst_page, link, body_names, offset=offset, skip=body_skip, page_limit=body_count):
                    link_count += 1

        front_toc = [entry for entry in front.get_toc() if 1 <= entry[2] <= front_count]
        body_toc = _shift_toc(body.get_toc(), offset=offset, skip=body_skip, body_pages=body_count)
        out.set_toc(front_toc + body_toc)

        out_path.parent.mkdir(parents=True, exist_ok=True)
        out.save(str(out_path), garbage=4, deflate=True)
        out.close()

        result = {
            "front_pages": front_count,
            "body_pages": body_count - body_skip,
            "total_pages": front_count + body_count - body_skip,
            "links": link_count,
            "bookmarks": len(front_toc) + len(body_toc),
        }
        return result
    finally:
        front.close()
        body.close()


def main() -> None:
    parser = argparse.ArgumentParser(description="合并 Word 前置页与 LaTeX 正文 PDF；保留内链和书签。")
    parser.add_argument("--front", type=Path, default=DEFAULT_FRONT, help="前置页 PDF，默认 frontmatter/frontmatter.pdf")
    parser.add_argument("--body", type=Path, default=DEFAULT_BODY, help="正文 PDF，默认 main_word.pdf")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUT, help="输出 PDF，默认 output/thesis.pdf")
    parser.add_argument("--front-pages", type=int, default=None, help="只使用前置页 PDF 的前 N 页；默认使用全部")
    parser.add_argument("--body-skip", type=int, default=0, help="跳过正文 PDF 开头 N 页；若正文仍含 LaTeX 封面，可设为 4")
    args = parser.parse_args()

    result = merge(
        args.front.expanduser(),
        args.body.expanduser(),
        args.output.expanduser(),
        front_pages=args.front_pages,
        body_skip=args.body_skip,
    )
    print(
        f"合并完成：前置页 {result['front_pages']} 页 + 正文 {result['body_pages']} 页"
        f" = {result['total_pages']} 页"
    )
    print(f"输出：{args.output}")
    print(f"保留链接 {result['links']} 个，书签 {result['bookmarks']} 条")


if __name__ == "__main__":
    main()
