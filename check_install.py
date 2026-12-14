"""Tells the launcher exactly which required piece is missing (so errors are specific, not vague)."""
import importlib
import sys

NEEDED = [("streamlit", "streamlit"), ("pandas", "pandas"), ("openpyxl", "openpyxl"), ("docx", "python-docx"),
          ("requests", "requests"), ("bs4", "beautifulsoup4"), ("pydantic", "pydantic"), ("yfinance", "yfinance"),
          ("ddgs", "ddgs"), ("pypdf", "pypdf")]
missing = []
for mod, pip_name in NEEDED:
    try:
        importlib.import_module(mod)
    except Exception as e:  # missing OR broken
        missing.append(f"{pip_name} ({type(e).__name__})")
if missing:
    print("MISSING:", ", ".join(missing))
    sys.exit(1)
print("All components present. Python", sys.version.split()[0])
