# PyInstaller spec – build with:  uv run pyinstaller packaging/kova.spec --noconfirm
# One shared runtime folder, four programs: Kova.exe, Kova RAG.exe, Kova LoRA.exe, Kova LLM Builder.exe
import re
from pathlib import Path
from PyInstaller.utils.hooks import collect_all, collect_submodules

ROOT = Path(SPECPATH).parent
PKG = ROOT / "packaging"
VERSION = re.search(r'^version = "(.+)"', (ROOT / "pyproject.toml").read_text(encoding="utf-8"), re.M).group(1)
datas = [
    (str(ROOT / "kova" / "static"), "kova/static"),
    (str(ROOT / "kova" / "train_script.py"), "kova"),
    (str(ROOT / "kova" / "eval_script.py"), "kova"),
    (str(ROOT / "kova" / "build_script.py"), "kova"),
    (str(ROOT / "kova" / "probe_script.py"), "kova"),
    (str(ROOT / "kova" / "hf_export.py"), "kova"),
    (str(ROOT / "kova" / "textclean.py"), "kova"),
] + [(str(PKG / ico), ".") for ico in ("kova.ico", "kova-rag.ico", "kova-lora.ico", "kova-builder.ico")]
binaries, hidden = [], []
for pkg in ("webview", "ddgs", "mcp", "uvicorn", "clr_loader", "pythonnet", "lxml", "primp", "fake_useragent"):
    try:
        d, b, h = collect_all(pkg)
        datas += d; binaries += b; hidden += h
    except Exception:
        pass
hidden += collect_submodules("kova") + ["websockets", "httptools", "tkinter"]

a = Analysis([str(PKG / "kova_desktop.py")], pathex=[str(ROOT)], binaries=binaries, datas=datas,
             hiddenimports=hidden, excludes=["torch", "transformers", "matplotlib", "PyQt5", "PyQt6", "PySide6"],
             noarchive=False)
pyz = PYZ(a.pure)


def version_file(name: str, desc: str) -> str:
    v = tuple(int(x) for x in VERSION.split(".")[:3]) + (0,)
    out = Path(workpath) / f"version-{name}.txt"
    out.write_text(f"""VSVersionInfo(
  ffi=FixedFileInfo(filevers={v}, prodvers={v}),
  kids=[StringFileInfo([StringTable('040904B0', [
    StringStruct('FileDescription', '{desc}'),
    StringStruct('ProductName', 'Kova'),  # one product name for all four (code signing policy)
    StringStruct('InternalName', '{name}'),
    StringStruct('FileVersion', '{VERSION}'),
    StringStruct('ProductVersion', '{VERSION}'),
    StringStruct('OriginalFilename', '{name}.exe')])]),
    VarFileInfo([VarStruct('Translation', [1033, 1200])])])""", encoding="utf-8")
    return str(out)


PROGRAMS = [("Kova", "kova_desktop.py", "kova.ico", "Kova – local agent harness"),
            ("Kova RAG", "kova_rag.py", "kova-rag.ico", "Kova RAG – knowledge bases for local models"),
            ("Kova LoRA", "kova_lora.py", "kova-lora.ico", "Kova LoRA – LoRA fine-tuning for local models"),
            ("Kova LLM Builder", "kova_builder.py", "kova-builder.ico", "Kova LLM Builder – build small language models")]
exes = []
for name, script, ico, desc in PROGRAMS:
    # same runtime + modules, only the entry script differs
    scripts = a.scripts[:-1] + [(Path(script).stem, str(PKG / script), "PYSOURCE")]
    exes.append(EXE(pyz, scripts, [], exclude_binaries=True, name=name, icon=str(PKG / ico),
                    console=False, upx=False, version=version_file(name, desc)))
coll = COLLECT(*exes, a.binaries, a.datas, name="Kova", upx=False)
