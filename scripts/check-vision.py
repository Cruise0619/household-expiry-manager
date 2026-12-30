"""Run the installed vision skill with local private configuration."""
import argparse
import importlib.util
import json
import os
from functools import partial
from pathlib import Path
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path)
    parser.add_argument("prompt")
    parser.add_argument("--config", type=Path,
                        default=Path.home() / ".codex/vision-private.json")
    args = parser.parse_args()
    key = ""
    try:
        config = json.loads(args.config.read_text(encoding="utf-8-sig"))
        key = config["api_key"].strip()
        endpoint = config["base_url"].rstrip("/")
        model = config["model"].strip()
        if not key or not model:
            raise ValueError("Missing configuration")
        if endpoint not in ("https://api.deepseek.com", "https://api.deepseek.com/v1"):
            raise ValueError("Unexpected endpoint")
        if not args.image.is_file():
            raise ValueError("Missing image")
        skill = Path.home() / ".agents/skills/vision/vision.py"
        spec = importlib.util.spec_from_file_location("local_vision_skill", skill)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        # Process-local settings only; no registry or persistent environment changes.
        os.environ.update(OPENAI_API_KEY=key, OPENAI_BASE_URL=endpoint,
                          VISION_MODEL=model, VISION_MAX_TOKENS="1200",
                          VISION_TEMPERATURE="0")
        module.OpenAI = partial(module.OpenAI, max_retries=0, timeout=45.0)
        result = module.vision(str(args.image), args.prompt, "openai",
                               module.PROVIDERS["openai"])
        if not result.strip():
            print("Request completed, but no visible answer was returned.", file=sys.stderr)
            return 2
        print(result.replace(key, "[REDACTED]"))
        return 0
    except Exception as error:
        # Never print exception bodies, configuration, headers, or credentials.
        status = getattr(error, "status_code", None)
        if isinstance(status, int):
            print(f"Vision request failed: HTTP {status}. No automatic retry.", file=sys.stderr)
        else:
            print(f"Vision check failed ({type(error).__name__}); verify the private configuration, image, dependencies and connection.", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
