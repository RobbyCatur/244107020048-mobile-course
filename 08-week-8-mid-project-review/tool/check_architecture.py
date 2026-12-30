"""Repeat P7 boundary scans against the project reviewed in P8."""
from pathlib import Path
import json
import re
import sys

project = Path(__file__).resolve().parents[2] / '07-week-7-clean-architecture/week7_clean_notes'
presentation = list(project.glob('lib/features/*/presentation/**/*.dart'))
domain_core = list(project.glob('lib/features/*/domain/**/*.dart')) + list(project.glob('lib/core/**/*.dart'))
checks = [
    ('presentation_infrastructure', presentation, r'Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode'),
    ('presentation_parsing', presentation, r'DateFormat|jsonDecode|toIso8601String|DateTime\.parse|\.toLocal\(\)'),
    ('presentation_repository_construction', presentation, r'Repository\('),
    ('domain_core_framework_imports', domain_core, r"import 'package:(flutter|dio|sqflite|firebase)"),
    ('presentation_storage_imports', presentation, r"import 'package:(sqflite|dio|shared_preferences)"),
]
result = {}
for name, files, pattern in checks:
    matches = []
    for file in files:
        for number, line in enumerate(file.read_text(encoding='utf-8').splitlines(), 1):
            if re.search(pattern, line):
                matches.append(f'{file.relative_to(project).as_posix()}:{number}: {line.strip()}')
    result[name] = {'pattern': pattern, 'files_scanned': len(files), 'matches': matches}
print(json.dumps(result, indent=2))
sys.exit(int(any(item['matches'] for item in result.values())))
