"""Summarise security and configuration events delivered by EventBridge.

The handler is deliberately read-only: it normalises an event into a single
structured log line so findings are searchable in CloudWatch without granting
the function permission to change anything.
"""

import json
import logging
import os

logger = logging.getLogger()
logger.setLevel(os.environ.get("LOG_LEVEL", "INFO"))


def _guardduty(detail):
    return {
        "title": detail.get("title"),
        "severity": detail.get("severity"),
        "type": detail.get("type"),
        "region": detail.get("region"),
        "resource_type": detail.get("resource", {}).get("resourceType"),
    }


def _security_hub(detail):
    findings = detail.get("findings") or [{}]
    finding = findings[0]
    return {
        "title": finding.get("Title"),
        "severity": finding.get("Severity", {}).get("Label"),
        "product": finding.get("ProductName"),
        "compliance": finding.get("Compliance", {}).get("Status"),
        "resources": [r.get("Id") for r in finding.get("Resources", [])],
    }


def _config(detail):
    evaluation = detail.get("newEvaluationResult", {})
    return {
        "rule": detail.get("configRuleName"),
        "compliance": evaluation.get("complianceType"),
        "resource_type": detail.get("resourceType"),
        "resource_id": detail.get("resourceId"),
    }


HANDLERS = {
    "aws.guardduty": _guardduty,
    "aws.securityhub": _security_hub,
    "aws.config": _config,
}


def handler(event, context):
    source = event.get("source", "unknown")
    summarise = HANDLERS.get(source)

    summary = {
        "source": source,
        "detail_type": event.get("detail-type"),
        "account": event.get("account"),
        "time": event.get("time"),
    }

    if summarise:
        summary.update(summarise(event.get("detail", {})))
    else:
        logger.warning("No summariser for source %s", source)

    logger.info("security_event %s", json.dumps(summary, default=str))

    return {"handled": bool(summarise), "summary": summary}
