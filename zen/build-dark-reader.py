#!/usr/bin/env python3
"""Write the Dark Reader part of userContent.css from the stylesheets of Dark Reader (MIT license), as it has fixed colors
instead of variables. Only needed when an update of Dark Reader adds or renames things.
Usage: build-dark-reader.py <addon@darkreader.org.xpi>"""
import pathlib, re, sys, zipfile

FILES = ["ui/popup/style.css", "ui/options/style.css", "ui/devtools/style.css", "ui/stylesheet-editor/style.css"]
COLORS = {
    "#141e24": "bg", "#193945": "selected", "#255461": "selected", "#15252c": "bg", "#316e7d": "border",
    "#53a1b3": "secondary", "#75b4c2": "secondary", "#7eb9c6": "secondary", "#8a8f92": "secondary", "#ffffff": "text", "#fff": "text",
    "white": "text", "#e96c4c": "accent", "hsl(255, 23%, 56%)": "accent", "#3bc077": "green", "#db4245": "red",
}
RGBA = {"20,30,36": "bg", "49,110,125": "border", "25,57,69": "selected", "233,108,76": "accent"}
COLOR = re.compile(r"#[0-9a-fA-F]{3,8}\b|rgba\([^)]*\)|hsl\([^)]*\)|\bwhite\b")
# All of these are written, also without a color, so that they keep overriding each other as before
PROPS = re.compile(r"(color|fill|stroke|background(-color|-image)?|outline(-color)?|box-shadow|text-shadow"
                   r"|border(-(top|right|bottom|left))?(-(color|style|width))?|--icon-color)$")


def convert(prop, value, on_accent):
    def swap(match):
        color = match[0].lower()
        if color.startswith("rgba"):
            *rgb, alpha = [part.strip() for part in color[5:-1].split(",")]
            name = RGBA.get(",".join(rgb))
            return f"color-mix(in srgb, var(--ow-{name}) {float(alpha) * 100:g}%, transparent)" if name else match[0]
        name = COLORS.get(color)
        if prop in ("color", "fill", "stroke", "--icon-color"):
            if name == "border":
                name = "secondary"
            if name == "text" and on_accent:
                name = "bg"
        return f"var(--ow-{name})" if name else match[0]
    return COLOR.sub(swap, value)


def rules(css):
    """Yield (selector, body) at the top level. The body of a media query holds more rules"""
    depth = start = 0
    for i, char in enumerate(css):
        if char == "{":
            if not depth:
                selector, body = css[start:i].strip(), i + 1
            depth += 1
        elif char == "}":
            depth -= 1
            if not depth:
                yield selector, css[body:i]
                start = i + 1


def build(css, indent):
    out = []
    for selector, body in rules(css):
        if selector.startswith("@media"):
            inner = build(body, indent + "  ")
            if inner:
                out.append(f"{indent}{selector} {{\n" + "\n".join(inner) + f"\n{indent}}}")
        elif not selector.startswith("@"):
            pairs = [d.split(":", 1) for d in body.split(";") if ":" in d]
            pairs = [(p.strip(), " ".join(v.replace("!important", "").split())) for p, v in pairs]
            on_accent = any(p.startswith("background") and "#e96c4c" in v for p, v in pairs)
            kept = [f"{p}: {convert(p, v, on_accent)} !important;" for p, v in pairs if PROPS.match(p) and "url(" not in v]
            if kept:
                out.append(f"{indent}{' '.join(selector.split())} {{ {' '.join(kept)} }}")
    return out


package = zipfile.ZipFile(sys.argv[1])
text = """/* Dark Reader's popup and settings. Written by build-dark-reader.py from Dark Reader's stylesheets
   (MIT license, https://github.com/darkreader/darkreader). */
"""
for name in FILES:
    css = re.sub(r"/\*.*?\*/", "", package.read(name).decode(), flags=re.S)
    page = name.replace("style.css", "index")
    text += f'\n@-moz-document regexp("moz-extension://[^/]+/{page}\\\\.html.*") {{\n' + "\n".join(build(css, "  ")) + "\n}\n"
text += """
/* Its short animations get stuck on the old colors when the mode changes while a page is open */
@-moz-document regexp("moz-extension://[^/]+/ui/(popup|options|devtools|stylesheet-editor)/index\\\\.html.*") {
  *, ::before, ::after { transition: none !important; }
}

/* The check mark is a white image, which needs a darker background in light mode */
@media (prefers-color-scheme: light) {
  @-moz-document regexp("moz-extension://[^/]+/ui/(popup|options)/index\\\\.html.*") {
    .check-button .checkbox__input:checked ~ .checkbox__checkmark { background-color: var(--ow-accent) !important; }
  }
}
"""
target = pathlib.Path(__file__).with_name("userContent.css")
begin, end = "/* BEGIN Dark Reader */\n", "/* END Dark Reader */\n"
before, rest = target.read_text().split(begin)
target.write_text(before + begin + text + end + rest.split(end)[1])
