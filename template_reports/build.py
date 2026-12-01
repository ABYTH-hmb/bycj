"""Fill the course's original DOCX package with one report per lab task."""
import argparse
from copy import deepcopy
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unicodedata
from zipfile import ZipFile

from lxml import etree as ET

ROOT = Path(__file__).resolve().parents[1]
TITLES = {
    "4.1": "实验语言规范理解",
    "4.2": "词法分析器设计与实现",
    "4.3": "语法分析器设计与实现",
    "4.4": "语义分析与中间代码生成",
}
NS = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
SPACE = "{http://www.w3.org/XML/1998/namespace}space"
HEADINGS = (15, 22, 30, 37, 44)


def w(tag):
    return "{%s}%s" % (NS, tag)


def node(tag, **attributes):
    return ET.Element(w(tag), {w(k): str(v) for k, v in attributes.items()})


def fill_cover(paragraph, value, is_title=False):
    fields = [r for r in paragraph.findall(w("r"))
              if r.find("./" + w("rPr") + "/" + w("u")) is not None]
    # The original underline spans 21 half-width spaces in 18 pt SimSun.
    font = 15 if is_title else 18
    width = sum(2 if unicodedata.east_asian_width(s) in "WF" else 1 for s in value)
    slots = max(0, round(21 * 18 / font) - width)
    for r in fields:
        if is_title:
            for tag in ("sz", "szCs"):
                r.find(w("rPr")).find(w(tag)).set(w("val"), str(2 * font))
    fields[0].find(w("t")).text = " " * (slots // 2) + value
    fields[1].find(w("t")).text = " " * (slots - slots // 2)


def insert_pr(props, tag, **attrs):
    # Keep the OOXML elements in schema order for Word and Writer.
    order = ("pStyle", "keepNext", "keepLines", "widowControl", "numPr", "tabs",
             "wordWrap", "snapToGrid", "spacing", "ind", "jc", "outlineLvl", "rPr")
    new = node(tag, **attrs)
    pos = order.index(tag)
    for index, item in enumerate(props):
        other = ET.QName(item).localname
        if other in order and order.index(other) > pos:
            props.insert(index, new)
            return
    props.append(new)


def paragraph(proto, value, kind):
    para = deepcopy(proto)
    props = para.find(w("pPr"))
    run = para.find(w("r"))
    for child in list(para):
        if child is not props and child is not run:
            para.remove(child)
    text = run.find(w("t"))
    text.text = value
    text.set(SPACE, "preserve")
    rprops = run.find(w("rPr"))
    if kind in ("code", "cell", "th"):
        insert_pr(props, "snapToGrid", val=0)
        insert_pr(props, "spacing", before=0, after=0, line=215 if kind == "code" else 245,
                  lineRule="atLeast")
        insert_pr(props, "jc", val="left")
        props.find(w("ind")).set(w("left"), "420" if kind == "code" else "0")
        fonts = rprops.find(w("rFonts"))
        fonts.set(w("ascii"), "Consolas" if kind == "code" else "Times New Roman")
        fonts.set(w("hAnsi"), fonts.get(w("ascii")))
        fonts.set(w("eastAsia"), "宋体")
        if kind == "th":
            fonts.addnext(node("b"))
        rprops.find(w("lang")).addprevious(node("sz", val=17 if kind == "code" else 20))
        rprops.find(w("lang")).addprevious(node("szCs", val=17 if kind == "code" else 20))
    elif kind == "h":
        insert_pr(props, "keepNext")
        insert_pr(props, "keepLines")
        insert_pr(props, "spacing", before=90, after=35)
        rprops.find(w("rFonts")).addnext(node("b"))
        rprops.find(w("lang")).addprevious(node("sz", val=23))
    else:
        insert_pr(props, "widowControl")
        insert_pr(props, "spacing", after=45)
    return para


def table(proto, lines, available):
    rows = [line.split("\t") for line in lines]
    count = len(rows[0])
    tbl = node("tbl")
    pr = node("tblPr")
    pr.append(node("tblW", w=available, type="dxa"))
    pr.append(node("tblInd", w=420, type="dxa"))
    borders = node("tblBorders")
    for side in ("top", "left", "bottom", "right", "insideH", "insideV"):
        borders.append(node(side, val="single", sz=4, color="8A8A8A"))
    pr.append(borders)
    pr.append(node("tblLayout", type="fixed"))
    margins = node("tblCellMar")
    for edge, size in (("top", 45), ("left", 70), ("bottom", 45), ("right", 70)):
        margins.append(node(edge, w=size, type="dxa"))
    pr.append(margins)
    tbl.append(pr)
    weights = [max(5, min(30, max(len(row[c]) for row in rows)) ** 0.87) for c in range(count)]
    # Reserve enough room for short column headings and share the rest by content.
    minimum = [min(1600, 165 + 100 * sum(
        2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in label
    )) for label in rows[0]]
    for c in range(count):
        identifiers = [row[c] for row in rows[1:] if row[c].isascii() and row[c].isidentifier()]
        if identifiers:
            minimum[c] = max(minimum[c], min(1650, 175 + 108 * max(map(len, identifiers))))
    remaining = available - sum(minimum)
    widths = [base + round(remaining * v / sum(weights)) for base, v in zip(minimum, weights)]
    widths[-1] += available - sum(widths)
    grid = node("tblGrid")
    grid.extend([node("gridCol", w=width) for width in widths])
    tbl.append(grid)
    for idx, row in enumerate(rows):
        tr = node("tr")
        trpr = node("trPr")
        trpr.append(node("cantSplit"))
        if idx == 0:
            trpr.append(node("tblHeader"))
        tr.append(trpr)
        for width, value in zip(widths, row):
            tc = node("tc")
            tcpr = node("tcPr")
            tcpr.append(node("tcW", w=width, type="dxa"))
            tc.append(tcpr)
            tc.append(paragraph(proto, value, "th" if idx == 0 else "cell"))
            tr.append(tc)
        tbl.append(tr)
    return tbl


def write_doc(template, output, number, sections):
    if len(sections) != len(HEADINGS) or not all(sections):
        raise ValueError("Each task must provide all five sections")
    with ZipFile(template) as source, ZipFile(output, "w") as result:
        tree = ET.fromstring(source.read("word/document.xml"))
        body = tree.find(w("body"))
        paragraphs = body.findall(w("p"))
        cover = [number + " " + TITLES[number]]
        for field in ("SCHOOL", "MAJOR", "CLASS", "STUDENT_ID", "AUTHOR", "DATE"):
            cover.append(os.environ.get("REPORT_" + field, ""))
        for i, value in enumerate(cover, 7):
            fill_cover(paragraphs[i], value, i == 7)
        for p in paragraphs[15:]:
            body.remove(p)
        section_end = body.find(w("sectPr"))
        for index, blocks in zip(HEADINGS, sections):
            heading = paragraphs[index]
            insert_pr(heading.find(w("pPr")), "keepNext")
            insert_pr(heading.find(w("pPr")), "spacing", before=120, after=45)
            section_end.addprevious(heading)
            proto = paragraphs[index + 1]
            for kind, value in blocks:
                if kind not in ("p", "h", "code"):
                    raise ValueError(kind)
                lines = value.splitlines()
                if kind == "code" and len(lines) > 1 and all(
                    line.count("\t") == lines[0].count("\t") > 0 for line in lines
                ) and all(not line.startswith("\t") for line in lines):
                    section_end.addprevious(table(proto, lines, 7880))
                else:
                    for i, line in enumerate(lines):
                        item = paragraph(proto, line.expandtabs(4), kind)
                        if number == "4.1" and index == HEADINGS[-1] and kind == "code" and i < len(lines) - 1:
                            insert_pr(item.find(w("pPr")), "keepNext")
                        section_end.addprevious(item)
        data = ET.tostring(tree, encoding="UTF-8", xml_declaration=True, standalone=True)
        for info in source.infolist():
            result.writestr(info, data if info.filename == "word/document.xml" else source.read(info))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=ROOT / "reports")
    ap.add_argument("--template", type=Path, default=Path(__file__).with_name("template.docx"))
    ap.add_argument("--number", choices=list(TITLES), action="append")
    ap.add_argument("--pdf", action="store_true", help="export using LibreOffice")
    args = ap.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.out) as tmp:
        stage = Path(tmp).resolve()
        docs = []
        for num in args.number or TITLES:
            if num == "4.1":
                from content41 import sections
                blocks = sections(ROOT)
            elif num == "4.4":
                from content44 import sections
                blocks = sections(ROOT)
            else:
                from contentfront import sections
                blocks = sections(ROOT, num)
            file = stage / f"{num}-{TITLES[num]}.docx"
            write_doc(args.template, file, num, blocks)
            docs.append(file)
        outputs = list(docs)
        if args.pdf:
            with tempfile.TemporaryDirectory() as profile:
                subprocess.run([shutil.which("libreoffice") or "soffice",
                                "-env:UserInstallation=" + Path(profile).as_uri(), "--headless",
                                "--convert-to", "pdf", "--outdir", str(stage), *map(str, docs)],
                               check=True)
            for doc in docs:
                pdf = doc.with_suffix(".pdf")
                with pdf.open("rb") as stream:
                    if stream.read(5) != b"%PDF-":
                        raise RuntimeError(f"PDF export failed for {doc.name}")
                outputs.append(pdf)
        for file in outputs:
            file.replace(args.out / file.name)


if __name__ == "__main__":
    main()
