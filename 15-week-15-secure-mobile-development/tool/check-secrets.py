"""Check project source for common credential formats without printing values."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
patterns = [
    re.compile(r"AIza[0-9A-Za-z_-]{35}"),
    re.compile(r"gh[pousr]_[0-9A-Za-z]{36,}"),
    re.compile(r"github_pat_[0-9A-Za-z_]{60,}"),
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
]
failures = []
for folder in (root / "lib", root / "android", root / "ios"):
    for path in folder.rglob("*"):
        if not path.is_file() or any(
            part in {"build", ".gradle", ".cxx", "Pods", ".symlinks"}
            for part in path.relative_to(root).parts
        ):
            continue
        if path.name in {"local.properties", "Generated.xcconfig", "flutter_export_environment.sh"}:
            continue
        if path.suffix not in {".dart", ".kt", ".swift", ".xml", ".plist", ".properties", ".json", ".kts", ".pem"}:
            continue
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if any(pattern.search(line) for pattern in patterns):
                failures.append(f"{path.relative_to(root)}:{number}")
for failure in failures:
    print(f"Credential pattern found: {failure}")
print(f"Credential pattern matches: {len(failures)}")
sys.exit(bool(failures))
