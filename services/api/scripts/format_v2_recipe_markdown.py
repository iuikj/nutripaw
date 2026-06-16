"""Format V2 recipe batch JSON outputs into readable Markdown.

Usage from ``services/api``:

    uv run python scripts/format_v2_recipe_markdown.py
    uv run python scripts/format_v2_recipe_markdown.py --input-dir outputs/v2-recipes --output outputs/v2-recipes.md

The Markdown focuses on ``week_light_plans``. Detailed nutrient data from
``report`` is reduced to weekly daily-total summary rows.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any


DEFAULT_INPUT_DIR = Path("outputs") / "v2-recipes"
DEFAULT_OUTPUT = Path("outputs") / "v2-recipes.md"


def _load_case_files(input_dir: Path) -> list[dict[str, Any]]:
    cases: list[dict[str, Any]] = []
    for path in sorted(input_dir.glob("*.json")):
        if path.name == "batch_summary.json":
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        data["_source_file"] = path.name
        cases.append(data)
    return cases


def _num(value: Any) -> float:
    try:
        return float(value or 0)
    except (TypeError, ValueError):
        return 0.0


def _fmt(value: float, digits: int = 1) -> str:
    if abs(value) < 0.00001:
        return "-"
    return f"{value:.{digits}f}".rstrip("0").rstrip(".")


def _md_escape(value: Any) -> str:
    text = "" if value is None else str(value)
    return text.replace("|", "\\|").replace("\n", "<br>")


def _food_list(ingredients: list[dict[str, Any]]) -> str:
    parts = []
    for item in ingredients:
        name = item.get("ingredient_name") or item.get("name") or "未命名食材"
        weight = _fmt(_num(item.get("weight_g") or item.get("weight")))
        parts.append(f"{name} {weight}g")
    return "；".join(parts)


def _sum_micro(meal_items: list[dict[str, Any]], field: str) -> float:
    total = 0.0
    for item in meal_items:
        micro = item.get("micro_nutrients") or {}
        raw = micro.get(field) or {}
        if isinstance(raw, dict):
            total += _num(raw.get("value"))
    return total


def _summarize_week_nutrients(weekly_plan: dict[str, Any]) -> dict[str, Any]:
    meals = ((weekly_plan.get("weekly_diet_plan") or {}).get("daily_diet_plans")) or []
    totals = {
        "meal_count": len(meals),
        "weight_g": 0.0,
        "protein_g": 0.0,
        "fat_g": 0.0,
        "carbs_g": 0.0,
        "fiber_g": 0.0,
        "calcium_mg": 0.0,
        "phosphorus_mg": 0.0,
        "taurine_mg": 0.0,
    }

    for meal in meals:
        items = meal.get("food_items") or []
        for item in items:
            totals["weight_g"] += _num(item.get("weight"))
            macro = item.get("macro_nutrients") or {}
            totals["protein_g"] += _num(macro.get("protein"))
            totals["fat_g"] += _num(macro.get("fat"))
            totals["carbs_g"] += _num(macro.get("carbohydrates"))
            totals["fiber_g"] += _num(macro.get("dietary_fiber"))
        totals["calcium_mg"] += _sum_micro(items, "calcium")
        totals["phosphorus_mg"] += _sum_micro(items, "phosphorus")
        totals["taurine_mg"] += _sum_micro(items, "taurine")

    totals["estimated_kcal"] = (
        totals["protein_g"] * 4
        + totals["fat_g"] * 9
        + totals["carbs_g"] * 4
    )
    return totals


def _report_week_map(case: dict[str, Any]) -> dict[int, dict[str, Any]]:
    report = ((case.get("final_state") or {}).get("report")) or {}
    monthly = (((report.get("pet_diet_plan") or {}).get("monthly_diet_plan")) or [])
    result: dict[int, dict[str, Any]] = {}
    for week in monthly:
        week_no = int(_num(week.get("oder")))
        if week_no:
            result[week_no] = week
    return result


def _pet_info(case: dict[str, Any]) -> dict[str, Any]:
    report = ((case.get("final_state") or {}).get("report")) or {}
    info = report.get("pet_information") or {}
    if info:
        return info
    return {}


def _case_markdown(case: dict[str, Any]) -> str:
    lines: list[str] = []
    case_name = case.get("case_name") or case.get("case_id") or "未命名案例"
    case_id = case.get("case_id") or ""
    pet = _pet_info(case)
    week_light_plans = ((case.get("final_state") or {}).get("week_light_plans")) or []
    report_weeks = _report_week_map(case)

    lines.append(f"## {_md_escape(case_name)}")
    lines.append("")
    lines.append(f"- Case ID: `{_md_escape(case_id)}`")
    if pet:
        pet_bits = [
            f"类型: {_md_escape(pet.get('pet_type'))}",
            f"品种: {_md_escape(pet.get('pet_breed'))}",
            f"年龄: {_md_escape(pet.get('pet_age'))} 月",
            f"体重: {_md_escape(pet.get('pet_weight'))} kg",
        ]
        lines.append(f"- 宠物信息: {'；'.join(pet_bits)}")
        if pet.get("health_status"):
            lines.append(f"- 健康状况: {_md_escape(pet.get('health_status'))}")
        if pet.get("special_requirements"):
            lines.append(f"- 需求: {_md_escape(pet.get('special_requirements'))}")
    lines.append("")

    lines.append("### 每周营养汇总（来自 report，按每日总量汇总）")
    lines.append("")
    lines.append("| 周 | 餐次 | 总重量(g/日) | 估算热量(kcal/日) | 蛋白(g) | 脂肪(g) | 碳水(g) | 纤维(g) | 钙(mg) | 磷(mg) | 牛磺酸(mg) |")
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for week in sorted(week_light_plans, key=lambda item: item.get("week_number", 0)):
        week_no = int(_num(week.get("week_number")))
        summary = _summarize_week_nutrients(report_weeks.get(week_no, {}))
        lines.append(
            "| "
            + " | ".join(
                [
                    str(week_no),
                    _fmt(summary["meal_count"], 0),
                    _fmt(summary["weight_g"]),
                    _fmt(summary["estimated_kcal"]),
                    _fmt(summary["protein_g"]),
                    _fmt(summary["fat_g"]),
                    _fmt(summary["carbs_g"]),
                    _fmt(summary["fiber_g"]),
                    _fmt(summary["calcium_mg"]),
                    _fmt(summary["phosphorus_mg"]),
                    _fmt(summary["taurine_mg"]),
                ]
            )
            + " |"
        )
    lines.append("")

    lines.append("### Week Light Plans")
    lines.append("")
    for week in sorted(week_light_plans, key=lambda item: item.get("week_number", 0)):
        week_no = int(_num(week.get("week_number")))
        lines.append(f"#### 第 {week_no} 周")
        lines.append("")
        lines.append(f"**原则**：{_md_escape(week.get('diet_adjustment_principle'))}")
        lines.append("")
        lines.append("| 餐次 | 时间 | 食材与克数 | 烹饪方式 |")
        lines.append("|---:|---|---|---|")
        for meal in week.get("meals") or []:
            lines.append(
                "| "
                + " | ".join(
                    [
                        _md_escape(meal.get("oder")),
                        _md_escape(meal.get("time")),
                        _md_escape(_food_list(meal.get("ingredients") or [])),
                        _md_escape(meal.get("cook_method")),
                    ]
                )
                + " |"
            )
        lines.append("")
        note = week.get("weekly_special_adjustment_note")
        if note:
            lines.append(f"**特殊调整**：{_md_escape(note)}")
            lines.append("")
        suggestions = week.get("suggestions") or []
        if suggestions:
            lines.append("**建议**：")
            for suggestion in suggestions:
                lines.append(f"- {_md_escape(suggestion)}")
            lines.append("")

    return "\n".join(lines).rstrip()


def build_markdown(cases: list[dict[str, Any]]) -> str:
    lines = [
        "# V2 食谱生成结果汇总",
        "",
        "说明：正文只展示 `week_light_plans` 的周计划、餐次、食材克数和建议；营养数据来自 `report`，已按每日总量汇总，不展开单个食材的详细微量营养素。",
        "",
    ]
    for case in cases:
        lines.append(_case_markdown(case))
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Format V2 recipe JSON outputs into readable Markdown.",
    )
    parser.add_argument("--input-dir", type=Path, default=DEFAULT_INPUT_DIR)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    cases = _load_case_files(args.input_dir)
    if not cases:
        raise SystemExit(f"no case JSON files found in {args.input_dir}")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(build_markdown(cases), encoding="utf-8")
    print(f"wrote {args.output} ({len(cases)} cases)")


if __name__ == "__main__":
    main()
