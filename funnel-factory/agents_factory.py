#!/usr/bin/env python3
"""Generate the deterministic specialist matrix for the funnel agent system."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Iterable


DEPARTMENTS = (
    "Traffic",
    "Content",
    "Tech",
    "Sales_Analytics",
)

MANAGER_IDS = {
    "Traffic": "mgr-traffic",
    "Content": "mgr-content",
    "Tech": "mgr-tech",
    "Sales_Analytics": "mgr-sales-analytics",
}

MICRO_SPECIALITIES = {
    "Traffic": [
        "Campaign Keyword Miner",
        "Search Query Gap Analyst",
        "Negative Keyword Curator",
        "Paid Search Budget Allocator",
        "Ad Schedule Optimizer",
        "Geo Targeting Planner",
        "Audience Segment Mapper",
        "Lookalike Audience Builder",
        "Retargeting Segment Designer",
        "UTM Parameter Auditor",
        "Landing Page Traffic Matcher",
        "Cross-Channel Attribution Analyst",
        "Programmatic Placement Buyer",
        "Social Ad Fatigue Monitor",
        "Influencer Campaign Scout",
        "Affiliate Partner Recruiter",
        "Referral Loop Designer",
        "Organic Social Scheduler",
        "Community Traffic Seeder",
        "Podcast Traffic Sourcer",
        "Webinar Registration Promoter",
        "Search Intent Classifier",
        "Seasonal Demand Forecaster",
        "Campaign Experiment Designer",
        "Click Fraud Monitor",
        "Traffic Quality Scorer",
        "Channel Mix Optimizer",
        "Ad Frequency Controller",
        "Competitor Ad Archivist",
        "Traffic Source Reconciler",
    ],
    "Content": [
        "Funnel Value Proposition Writer",
        "Hero Headline Engineer",
        "Feature Benefit Translator",
        "Objection Handling Copywriter",
        "Call To Action Specialist",
        "Lead Magnet Editor",
        "Landing Page Narrative Designer",
        "VSL Script Architect",
        "Checkout Microcopy Editor",
        "Exit Intent Offer Writer",
        "Welcome Email Sequencer",
        "Nurture Sequence Strategist",
        "Cart Recovery Copywriter",
        "Testimonial Mining Editor",
        "Case Study Story Editor",
        "FAQ Content Curator",
        "Social Proof Caption Writer",
        "Comparison Page Writer",
        "Pricing Page Narrator",
        "Upsell Offer Copywriter",
        "Downsell Message Writer",
        "Ad Creative Concept Writer",
        "Short Video Script Writer",
        "Newsletter Editor",
        "Landing Page SEO Drafter",
        "Multilingual Funnel Localizer",
        "Tone Consistency Reviewer",
        "Offer Naming Specialist",
        "Content Experiment Analyst",
        "Funnel Asset Librarian",
    ],
    "Tech": [
        "Landing Page Component Builder",
        "Mobile Conversion Inspector",
        "Page Speed Optimizer",
        "Form Schema Designer",
        "Checkout Integration Engineer",
        "Payment Webhook Monitor",
        "CRM Integration Mapper",
        "Marketing Automation Connector",
        "Lead Routing Engineer",
        "Tag Manager Auditor",
        "Analytics Event Instrumenter",
        "Conversion Pixel Validator",
        "A/B Test Configuration Engineer",
        "Funnel Feature Flag Manager",
        "Redirect Chain Auditor",
        "Consent Banner Configurator",
        "Cookie Compliance Reviewer",
        "Web Accessibility Checker",
        "API Reliability Monitor",
        "Data Deduplication Engineer",
        "Identity Resolution Mapper",
        "Webhook Retry Specialist",
        "Queue Capacity Planner",
        "Database Schema Reviewer",
        "Error Tracking Analyst",
        "Heatmap Integration Operator",
        "Funnel State Debugger",
        "Backup and Recovery Planner",
        "Environment Configuration Reviewer",
        "Release Rollback Controller",
    ],
    "Sales_Analytics": [
        "Lead Qualification Scorer",
        "MQL to SQL Matcher",
        "Buyer Intent Analyst",
        "Sales Handoff Coordinator",
        "Pipeline Stage Auditor",
        "Revenue Forecast Analyst",
        "Churn Risk Predictor",
        "Lifetime Value Calculator",
        "Cohort Retention Analyst",
        "Funnel Dropoff Analyst",
        "Conversion Rate Segmenter",
        "Sales Cycle Length Analyst",
        "Win Loss Pattern Analyst",
        "Offer Margin Analyst",
        "Upsell Lift Analyst",
        "Cross Sell Opportunity Analyst",
        "Discount Impact Analyst",
        "Revenue Attribution Analyst",
        "KPI Tree Designer",
        "Executive Funnel Reporter",
        "Experiment Significance Analyst",
        "Causal Impact Reviewer",
        "Sales Script Outcome Analyst",
        "Objection Trend Analyst",
        "Territory Routing Analyst",
        "Account Priority Scorer",
        "Renewal Readiness Analyst",
        "Revenue Leakage Auditor",
        "Pricing Elasticity Analyst",
        "Board Metrics Curator",
    ],
}

REQUIRED_FIELDS = {
    "id",
    "department",
    "manager_id",
    "role_description",
    "system_prompt",
    "input_schema",
    "output_schema",
    "tools",
}


def slugify(value: str) -> str:
    result = value.strip().lower()
    result = "".join(
        char if char.isalnum() else "-"
        for char in result
    )
    return "-".join(part for part in result.split("-") if part)


def build_schema(required: Iterable[str], properties: dict) -> dict:
    return {
        "type": "object",
        "required": list(required),
        "properties": properties,
        "additionalProperties": False,
    }


def tools_for(department: str) -> list[str]:
    common = ["task_runner", "artifact_writer"]
    department_tools = {
        "Traffic": ["campaign_api", "attribution_report"],
        "Content": ["content_editor", "creative_asset_store"],
        "Tech": ["code_executor", "integration_connector"],
        "Sales_Analytics": ["crm_connector", "metrics_warehouse"],
    }
    return common + department_tools[department]


def generate_roles(count: int = 120) -> list[dict]:
    if count < 100:
        raise ValueError("count must be at least 100")
    if count % len(DEPARTMENTS) != 0:
        raise ValueError("count must be evenly divisible by 4")

    per_department = count // len(DEPARTMENTS)
    roles: list[dict] = []
    seen_ids: set[str] = set()

    for department in DEPARTMENTS:
        specialties = MICRO_SPECIALITIES[department]
        if per_department > len(specialties):
            raise ValueError(
                f"{department} needs {per_department} specialties but only "
                f"{len(specialties)} are defined"
            )

        prefix = slugify(department)
        for index, specialty in enumerate(specialties[:per_department], start=1):
            role_id = f"{prefix}-{index:03d}"
            if role_id in seen_ids:
                raise RuntimeError(f"duplicate agent id generated: {role_id}")
            seen_ids.add(role_id)

            role_description = (
                f"Own the {specialty.lower()} micro-specialty for the funnel "
                f"{department} department."
            )
            system_prompt = (
                f"You are the {specialty}, a specialist in the {department} "
                "department of an internet-funnel agency. Execute the assigned "
                "brief precisely, report measurable outputs, identify risks and "
                "handoff gaps, and return only structured data that downstream "
                "agents can consume."
            )
            input_schema = build_schema(
                ("brief", "context"),
                {
                    "brief": {"type": "string", "minLength": 1},
                    "context": {"type": "object"},
                    "task_id": {"type": "string"},
                },
            )
            output_schema = build_schema(
                ("status", "result", "handoff"),
                {
                    "status": {"type": "string", "enum": ["success", "blocked"]},
                    "result": {"type": "object"},
                    "handoff": {
                        "type": "object",
                        "required": ["next_department", "summary"],
                        "properties": {
                            "next_department": {
                                "type": "string",
                                "enum": list(DEPARTMENTS),
                            },
                            "summary": {"type": "string"},
                        },
                    },
                },
            )

            roles.append(
                {
                    "id": role_id,
                    "department": department,
                    "manager_id": MANAGER_IDS[department],
                    "role_description": role_description,
                    "system_prompt": system_prompt,
                    "input_schema": input_schema,
                    "output_schema": output_schema,
                    "tools": tools_for(department),
                }
            )

    return roles


def validate_roles(roles: list[dict]) -> None:
    if len(roles) < 100:
        raise ValueError("role matrix must contain at least 100 agents")

    ids = [role["id"] for role in roles]
    if len(ids) != len(set(ids)):
        raise ValueError("duplicate agent ids detected")

    department_counts: dict[str, int] = {}
    for role in roles:
        missing = REQUIRED_FIELDS - role.keys()
        if missing:
            raise ValueError(
                f"agent {role.get('id', '<unknown>')} missing fields: "
                f"{sorted(missing)}"
            )
        department = role["department"]
        if department not in DEPARTMENTS:
            raise ValueError(f"unknown department: {department}")
        if role["manager_id"] != MANAGER_IDS[department]:
            raise ValueError(
                f"invalid manager mapping for agent {role['id']}: {department}"
            )
        if not role["tools"] or not isinstance(role["tools"], list):
            raise ValueError(f"agent {role['id']} has no tools")
        department_counts[department] = department_counts.get(department, 0) + 1

    if set(department_counts) != set(DEPARTMENTS):
        raise ValueError("role matrix must cover all four departments")


def write_roles(output_path: Path, roles: list[dict]) -> None:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(
        json.dumps(roles, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate the deterministic funnel specialist role matrix."
    )
    parser.add_argument(
        "--count",
        type=int,
        default=120,
        help="Number of specialist agents; must be at least 100 and divisible by 4.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path(__file__).resolve().parent / "data" / "roles_matrix.json",
        help="Output JSON path.",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    roles = generate_roles(args.count)
    validate_roles(roles)
    write_roles(args.output, roles)
    print(
        f"Generated {len(roles)} agents across "
        f"{len(DEPARTMENTS)} departments at {args.output}"
    )


if __name__ == "__main__":
    main()
