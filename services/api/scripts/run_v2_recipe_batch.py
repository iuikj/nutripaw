"""Run V2 diet-plan generation for sample pet profiles.

Usage from ``services/api``:

    uv run python scripts/run_v2_recipe_batch.py
    uv run python scripts/run_v2_recipe_batch.py --output-dir outputs/v2-recipes

The runner currently includes the first sample profile only. It is structured as
a batch runner so more profiles can be appended to ``PET_CASES`` later without
changing the execution path.
"""

from __future__ import annotations

import argparse
import asyncio
import json
import sys
import uuid
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from src.agent.v2.graph import graph
from src.agent.v2.utils.context import ContextV2
from src.utils.strtuct import PetInformation


PET_CASES: list[dict[str, Any]] = [
    {
        "id": "adult_medium_dog_balanced",
        "name": "成年中型犬日常均衡",
        "pet_information": {
            "pet_type": "dog",
            "pet_breed": "Golden Retriever",
            "pet_age": 36,
            "pet_weight": 28.0,
            "health_status": "健康，体况正常，日常活动量中等",
            "special_requirements": (
                "制定适合成年中型犬的日常均衡鲜食计划，强调蛋白质、脂肪、"
                "碳水和蔬菜搭配均衡，周间食材轮换明显"
            ),
            "allergens": [],
            "health_issues": [],
        },
    },
    {
        "id": "small_dog_weight_management",
        "name": "小型犬体重管理",
        "pet_information": {
            "pet_type": "dog",
            "pet_breed": "Poodle",
            "pet_age": 48,
            "pet_weight": 7.8,
            "health_status": "轻度超重，运动量偏低，食欲较好",
            "special_requirements": "制定低脂、控热量、增加饱腹感的体重管理食谱，避免高油脂食材，保留足够优质蛋白",
            "allergens": [],
            "health_issues": ["overweight", "low_activity"],
        },
    },
    {
        "id": "puppy_growth",
        "name": "幼犬成长发育",
        "pet_information": {
            "pet_type": "dog",
            "pet_breed": "Corgi",
            "pet_age": 7,
            "pet_weight": 6.5,
            "health_status": "幼犬，处于快速生长期，精神食欲正常",
            "special_requirements": "制定适合幼犬成长的高营养密度食谱，关注蛋白质、钙磷比例、DHA 和消化友好性",
            "allergens": [],
            "health_issues": ["growth_stage"],
        },
    },
    {
        "id": "senior_dog_joint_care",
        "name": "老年犬关节护理",
        "pet_information": {
            "pet_type": "dog",
            "pet_breed": "Labrador Retriever",
            "pet_age": 108,
            "pet_weight": 30.0,
            "health_status": "老年犬，活动量下降，偶有关节僵硬",
            "special_requirements": "制定老年犬关节友好食谱，控制热量，增加优质蛋白、Omega-3、抗氧化蔬菜，避免过度增重",
            "allergens": [],
            "health_issues": ["senior", "joint_care", "reduced_activity"],
        },
    },
    {
        "id": "sensitive_stomach_dog",
        "name": "肠胃敏感犬",
        "pet_information": {
            "pet_type": "dog",
            "pet_breed": "Shiba Inu",
            "pet_age": 30,
            "pet_weight": 10.5,
            "health_status": "肠胃敏感，偶发软便，换粮适应慢",
            "special_requirements": "制定易消化、低刺激、食材简单的鲜食计划，优先温和蛋白和易消化碳水，避免复杂混搭",
            "allergens": ["beef"],
            "health_issues": ["sensitive_stomach", "soft_stool"],
        },
    },
    {
        "id": "adult_cat_balanced",
        "name": "成年猫日常均衡",
        "pet_information": {
            "pet_type": "cat",
            "pet_breed": "British Shorthair",
            "pet_age": 36,
            "pet_weight": 4.8,
            "health_status": "健康成年猫，室内饲养，活动量中等偏低",
            "special_requirements": "制定高动物蛋白、适量脂肪、低碳水的成年猫日常食谱，关注牛磺酸和水分摄入",
            "allergens": [],
            "health_issues": [],
        },
    },
    {
        "id": "neutered_cat_weight_control",
        "name": "绝育猫体重控制",
        "pet_information": {
            "pet_type": "cat",
            "pet_breed": "Domestic Shorthair",
            "pet_age": 42,
            "pet_weight": 5.9,
            "health_status": "已绝育，轻度超重，室内活动少",
            "special_requirements": "制定绝育猫控重食谱，降低热量密度，增加饱腹感，保持高蛋白和充足水分",
            "allergens": [],
            "health_issues": ["neutered", "overweight", "low_activity"],
        },
    },
    {
        "id": "kitten_growth",
        "name": "幼猫成长发育",
        "pet_information": {
            "pet_type": "cat",
            "pet_breed": "Ragdoll",
            "pet_age": 6,
            "pet_weight": 2.6,
            "health_status": "幼猫，生长期，食欲正常",
            "special_requirements": "制定幼猫成长食谱，强调高质量动物蛋白、脂肪、钙磷平衡、牛磺酸和消化友好性",
            "allergens": [],
            "health_issues": ["growth_stage"],
        },
    },
    {
        "id": "senior_cat_kidney_support",
        "name": "老年猫肾脏友好",
        "pet_information": {
            "pet_type": "cat",
            "pet_breed": "American Shorthair",
            "pet_age": 120,
            "pet_weight": 4.3,
            "health_status": "老年猫，饮水偏少，需关注肾脏负担；未设定处方病阶段",
            "special_requirements": "制定老年猫肾脏友好型日常食谱，强调高水分、适量优质蛋白、控制磷负担，避免高盐食材",
            "allergens": [],
            "health_issues": ["senior", "kidney_support", "low_water_intake"],
        },
    },
    {
        "id": "cat_skin_coat_support",
        "name": "皮肤毛发敏感猫",
        "pet_information": {
            "pet_type": "cat",
            "pet_breed": "Maine Coon",
            "pet_age": 30,
            "pet_weight": 6.2,
            "health_status": "皮肤较敏感，偶有掉毛增多，精神食欲正常",
            "special_requirements": "制定支持皮肤和毛发健康的食谱，增加 Omega-3、优质动物蛋白和维生素相关食材，避免常见过敏源",
            "allergens": ["chicken"],
            "health_issues": ["skin_sensitivity", "coat_support"],
        },
    },
]


def _jsonable(value: Any) -> Any:
    """Convert Pydantic/LangChain objects in LangGraph state to JSON-safe data."""
    if hasattr(value, "model_dump"):
        return value.model_dump(mode="json")
    if isinstance(value, dict):
        return {str(k): _jsonable(v) for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [_jsonable(item) for item in value]
    return value


def _select_final_state(state: dict[str, Any]) -> dict[str, Any]:
    return {
        "week_light_plans": _jsonable(state.get("week_light_plans", [])),
        "report": _jsonable(state.get("report")),
    }


async def run_case(case: dict[str, Any], *, user_id: str) -> dict[str, Any]:
    pet_information = PetInformation(**case["pet_information"])
    thread_id = f"recipe-batch-{case['id']}-{uuid.uuid4().hex[:8]}"

    final_state = await graph.ainvoke(
        input={"pet_information": pet_information},
        config={"configurable": {"thread_id": thread_id, "user_id": user_id}},
        context=ContextV2(user_id=user_id, pet_information=pet_information),
    )

    return {
        "case_id": case["id"],
        "case_name": case["name"],
        "thread_id": thread_id,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "final_state": _select_final_state(final_state),
    }


async def run_batch(
    cases: list[dict[str, Any]],
    *,
    output_dir: Path,
    user_id: str,
    delay_seconds: float,
    skip_existing: bool,
) -> None:
    output_dir.mkdir(parents=True, exist_ok=True)
    batch_results: list[dict[str, Any]] = []

    for index, case in enumerate(cases, start=1):
        case_path = output_dir / f"{case['id']}.json"
        if skip_existing and case_path.exists():
            print(f"[{index}/{len(cases)}] skipping existing {case['id']} - {case['name']}")
            try:
                batch_results.append(json.loads(case_path.read_text(encoding="utf-8")))
            except json.JSONDecodeError:
                print(f"  existing file is not valid JSON, rerunning {case['id']}")
            else:
                continue

        print(f"[{index}/{len(cases)}] running {case['id']} - {case['name']}")
        result = await run_case(case, user_id=user_id)
        batch_results.append(result)

        case_path.write_text(
            json.dumps(result, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        print(f"  wrote {case_path}")
        print(json.dumps(result["final_state"], ensure_ascii=False, indent=2))

        if delay_seconds > 0 and index < len(cases):
            print(f"  sleeping {delay_seconds:g}s before next case")
            await asyncio.sleep(delay_seconds)

    summary_path = output_dir / "batch_summary.json"
    summary_path.write_text(
        json.dumps(batch_results, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"batch summary written to {summary_path}")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run V2 recipe generation and output week_light_plans/report from final state.",
    )
    parser.add_argument(
        "--case",
        dest="case_id",
        help="Case id to run. Defaults to the first configured case.",
    )
    parser.add_argument(
        "--all",
        action="store_true",
        help="Run all configured cases.",
    )
    parser.add_argument(
        "--start-from",
        help="Run from this case id through the end, preserving configured order.",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("outputs") / "v2-recipes",
        help="Directory for JSON outputs.",
    )
    parser.add_argument(
        "--user-id",
        default="recipe-batch",
        help="User id injected into ContextV2.",
    )
    parser.add_argument(
        "--delay-seconds",
        type=float,
        default=0,
        help="Delay between cases. Cases are always run one by one.",
    )
    parser.add_argument(
        "--rerun-existing",
        action="store_true",
        help="Rerun cases even when their output JSON already exists.",
    )
    return parser.parse_args()


def select_cases(args: argparse.Namespace) -> list[dict[str, Any]]:
    cases = PET_CASES
    if args.start_from:
        start_index = next(
            (index for index, case in enumerate(cases) if case["id"] == args.start_from),
            None,
        )
        if start_index is None:
            known = ", ".join(case["id"] for case in cases)
            raise SystemExit(f"unknown start-from case id: {args.start_from}. known: {known}")
        cases = cases[start_index:]

    if args.all:
        return cases
    if args.case_id:
        matches = [case for case in cases if case["id"] == args.case_id]
        if not matches:
            known = ", ".join(case["id"] for case in cases)
            raise SystemExit(f"unknown case id: {args.case_id}. known: {known}")
        return matches
    return cases[:1]


def main() -> None:
    args = parse_args()
    asyncio.run(
        run_batch(
            select_cases(args),
            output_dir=args.output_dir,
            user_id=args.user_id,
            delay_seconds=args.delay_seconds,
            skip_existing=not args.rerun_existing,
        )
    )


if __name__ == "__main__":
    main()
