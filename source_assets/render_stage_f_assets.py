import json
import sys
from pathlib import Path

SOURCE_ROOT = Path(__file__).resolve().parent
if str(SOURCE_ROOT) not in sys.path:
    sys.path.insert(0, str(SOURCE_ROOT))

from stage_f_assets.pipeline import run_stage_f_pipeline


def main() -> None:
    repo_root = SOURCE_ROOT.parent
    summary = run_stage_f_pipeline(repo_root)
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
