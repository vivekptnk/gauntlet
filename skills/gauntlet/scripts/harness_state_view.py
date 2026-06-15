#!/usr/bin/env python3
"""Render a gauntlet .harness directory as a compact status dashboard."""

from __future__ import annotations

import argparse
import json
import re
from collections import Counter
from pathlib import Path
from typing import Any


def resolve_harness(path: str) -> Path:
    candidate = Path(path).expanduser().resolve()
    if candidate.name == ".harness":
        return candidate
    return candidate / ".harness"


def load_json(path: Path) -> tuple[Any | None, str | None]:
    if not path.exists():
        return None, f"missing {path.name}"
    try:
        return json.loads(path.read_text(encoding="utf-8")), None
    except json.JSONDecodeError as exc:
        return None, f"invalid {path.name}: {exc}"


def feature_items(data: Any) -> list[dict[str, Any]]:
    if isinstance(data, dict):
        raw_items = data.get("features") or data.get("goals") or []
    elif isinstance(data, list):
        raw_items = data
    else:
        raw_items = []

    items = []
    for index, item in enumerate(raw_items, start=1):
        if isinstance(item, dict):
            goal = item.get("goal") or item.get("title") or item.get("name") or ""
            items.append(
                {
                    "id": str(item.get("id") or index),
                    "status": str(item.get("status") or "unknown"),
                    "goal": str(goal),
                    "source": str(item.get("source") or ""),
                    "verification_contract": str(item.get("verification_contract") or ""),
                }
            )
        else:
            items.append(
                {
                    "id": str(index),
                    "status": "unknown",
                    "goal": str(item),
                    "source": "",
                    "verification_contract": "",
                }
            )
    return items


def progress_summary(path: Path) -> dict[str, Any]:
    if not path.exists():
        return {"exists": False, "entry_count": 0, "last_entry": ""}

    text = path.read_text(encoding="utf-8")
    headings = [
        line.strip("# ").strip()
        for line in text.splitlines()
        if line.startswith("## ") and not line.startswith("### ")
    ]
    return {
        "exists": True,
        "entry_count": len(headings),
        "last_entry": headings[-1] if headings else "",
    }


def backlog_summary(path: Path) -> dict[str, Any]:
    if not path.exists():
        return {"exists": False, "item_count": 0, "severity_counts": {}}

    text = path.read_text(encoding="utf-8")
    item_lines = [line for line in text.splitlines() if line.startswith("- **")]
    severities = Counter()
    for line in item_lines:
        match = re.search(r"\[(critical|high|medium|low)\]", line, re.IGNORECASE)
        if match:
            severities[match.group(1).lower()] += 1
    return {
        "exists": True,
        "item_count": len(item_lines),
        "severity_counts": dict(sorted(severities.items())),
    }


def build_dashboard(harness: Path) -> dict[str, Any]:
    feature_data, feature_error = load_json(harness / "feature-list.json")
    features = feature_items(feature_data)
    status_counts = Counter(item["status"] for item in features)

    metadata = feature_data if isinstance(feature_data, dict) else {}
    warnings = []
    if feature_error:
        warnings.append(feature_error)
    for required in ("progress.md", "audit-backlog.md"):
        if not (harness / required).exists():
            warnings.append(f"missing {required}")

    return {
        "harness": str(harness),
        "project": metadata.get("project", ""),
        "mission": metadata.get("mission", ""),
        "baseline": metadata.get("baseline", {}),
        "features": features,
        "status_counts": dict(sorted(status_counts.items())),
        "progress": progress_summary(harness / "progress.md"),
        "audit_backlog": backlog_summary(harness / "audit-backlog.md"),
        "warnings": warnings,
    }


def markdown_table(rows: list[list[str]]) -> str:
    if not rows:
        return ""
    widths = [max(len(row[column]) for row in rows) for column in range(len(rows[0]))]
    rendered = []
    for row_index, row in enumerate(rows):
        rendered.append(
            "| "
            + " | ".join(value.ljust(widths[index]) for index, value in enumerate(row))
            + " |"
        )
        if row_index == 0:
            rendered.append("| " + " | ".join("-" * width for width in widths) + " |")
    return "\n".join(rendered)


def render_markdown(dashboard: dict[str, Any]) -> str:
    lines = ["# gauntlet harness dashboard", ""]
    lines.append(f"Harness: `{dashboard['harness']}`")
    if dashboard["project"]:
        lines.append(f"Project: **{dashboard['project']}**")
    if dashboard["mission"]:
        lines.append(f"Mission: {dashboard['mission']}")

    baseline = dashboard["baseline"]
    if isinstance(baseline, dict) and baseline:
        lines.extend(["", "## Baseline"])
        if baseline.get("date"):
            lines.append(f"- Date: {baseline['date']}")
        if baseline.get("result"):
            lines.append(f"- Result: {baseline['result']}")
        if baseline.get("gate"):
            lines.append(f"- Gate: {baseline['gate']}")

    lines.extend(["", "## Feature status"])
    status_rows = [["Status", "Count"]]
    for status, count in dashboard["status_counts"].items():
        status_rows.append([status, str(count)])
    if len(status_rows) == 1:
        status_rows.append(["none", "0"])
    lines.append(markdown_table(status_rows))

    lines.extend(["", "## Features"])
    feature_rows = [["ID", "Status", "Goal"]]
    for item in dashboard["features"]:
        feature_rows.append([item["id"], item["status"], item["goal"]])
    if len(feature_rows) == 1:
        feature_rows.append(["-", "-", "No features recorded"])
    lines.append(markdown_table(feature_rows))

    backlog = dashboard["audit_backlog"]
    lines.extend(["", "## Audit backlog"])
    if backlog["exists"]:
        severity = ", ".join(
            f"{key}: {value}" for key, value in backlog["severity_counts"].items()
        )
        suffix = f" ({severity})" if severity else ""
        lines.append(f"- Items: {backlog['item_count']}{suffix}")
    else:
        lines.append("- Not present")

    progress = dashboard["progress"]
    lines.extend(["", "## Progress"])
    if progress["exists"]:
        lines.append(f"- Entries: {progress['entry_count']}")
        if progress["last_entry"]:
            lines.append(f"- Last entry: {progress['last_entry']}")
    else:
        lines.append("- Not present")

    if dashboard["warnings"]:
        lines.extend(["", "## Warnings"])
        for warning in dashboard["warnings"]:
            lines.append(f"- {warning}")

    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Render a gauntlet .harness directory as Markdown or JSON."
    )
    parser.add_argument(
        "path",
        nargs="?",
        default=".",
        help="Repo root or .harness directory. Defaults to the current directory.",
    )
    parser.add_argument("--json", action="store_true", help="Emit JSON instead of Markdown.")
    args = parser.parse_args()

    dashboard = build_dashboard(resolve_harness(args.path))
    if args.json:
        print(json.dumps(dashboard, indent=2, sort_keys=True))
    else:
        print(render_markdown(dashboard), end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
