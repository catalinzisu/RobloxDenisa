"""Genereaza build/Builder.lua din tools/Builder.template.lua + scripturile din src/."""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = {
    "TasteSiGogosele": "src/ServerScriptService/TasteSiGogosele.server.lua",
    "Checkpoints": "src/ServerScriptService/Checkpoints.server.lua",
    "AnimatieDiva": "src/StarterPlayerScripts/AnimatieDiva.client.lua",
    "TejgheaPrompt": "src/Workspace/TejgheaPrompt.server.lua",
    "LatteSip": "src/ServerStorage/LatteSip.server.lua",
    "Cadouri": "src/ServerScriptService/Cadouri.server.lua",
    "Decor": "src/StarterPlayerScripts/Decor.client.lua",
}


def long_string(text: str) -> str:
    level = 1
    while "]" + "=" * level + "]" in text:
        level += 1
    eq = "=" * level
    return f"[{eq}[\n{text}]{eq}]"


def main() -> None:
    template = (ROOT / "tools/Builder.template.lua").read_text(encoding="utf-8")
    lines = ["local SOURCES = {"]
    for name, rel in SCRIPTS.items():
        src = (ROOT / rel).read_text(encoding="utf-8")
        lines.append(f"\t{name} = {long_string(src)},")
    lines.append("}")
    marker = "--@@SOURCES@@"
    assert template.count(marker) == 1
    out = template.replace(marker, "\n".join(lines))
    dest = ROOT / "build/Builder.lua"
    dest.parent.mkdir(exist_ok=True)
    dest.write_text(out, encoding="utf-8", newline="\n")
    print(f"scris {dest.relative_to(ROOT)} ({len(out)} caractere)")


if __name__ == "__main__":
    main()
