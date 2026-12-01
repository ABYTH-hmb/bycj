"""Generate the four template-based DOCX reports and their PDFs."""
from pathlib import Path
import subprocess
import sys


if __name__ == "__main__":
    builder = Path(__file__).resolve().parents[1] / "template_reports" / "build.py"
    subprocess.run([sys.executable, str(builder), "--pdf", *sys.argv[1:]], check=True)
