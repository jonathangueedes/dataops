# Lab 05 — MCP agents

> **Implementation repository:** [dataops-lab-05-mcp-agents](https://github.com/jonathangueedes/dataops-lab-05-mcp-agents)

**Status:** planned

## Goal

Expose DataOps tools to a multi-agent system through MCP, with scoped permissions and human approval for writes.

## Scope

- MCP servers for:
  - AWS Emulator (S3, SQS, Step Functions, EMR API)
  - dbt
  - Airflow
  - Kubernetes
  - Git
- A gateway with authentication, audit logs, and tool allowlists.
- Read-only tools first.
- Human-in-the-loop approval for write actions.
- Evaluation harness for tool selection and safety.

## Deliverables

- MCP server implementations or wrappers.
- A multi-agent workflow for at least one use case:
  - pipeline copilot;
  - incident triage;
  - dbt model review.
- Audit logs and permission tests.
- A safety and evaluation report.

## Acceptance criteria

- An agent can answer a DataOps question using read-only tools.
- A write action requires explicit approval.
- Every tool call is audited.
- The agent cannot reach real AWS credentials.
- The evaluation suite covers expected tool choices and refusal cases.

## Out of scope

- Autonomous production changes.
- Broad cluster-admin or AWS-admin permissions.
- Agents with access to customer data.

## Notes

MCP is a protocol, not an agent framework. The orchestrator can be LangGraph, CrewAI, AutoGen, or another framework. Start with a small set of high-value tools and grow deliberately.
