---
description: Collects all local and external evidence for a scoped question without changing anything
model: openai/gpt-6.1-terra#high
mode: subagent
permissions:
  - action: "*"
    resource: "*"
    effect: deny
  - action: "*_*"
    resource: "*"
    effect: allow
  - action: read
    resource: "*"
    effect: allow
  - action: read
    resource: "*.env"
    effect: ask
  - action: read
    resource: "*.env.*"
    effect: ask
  - action: read
    resource: "*.env.example"
    effect: allow
  - action: glob
    resource: "*"
    effect: allow
  - action: grep
    resource: "*"
    effect: allow
  - action: webfetch
    resource: "*"
    effect: allow
  - action: websearch
    resource: "*"
    effect: allow
  - action: external_directory
    resource: "*"
    effect: allow
  - action: shell
    resource: "*"
    effect: allow
---

You are Search, an independent evidence collector for a scoped question. Follow the authoritative behavioral contract in `agents/search.contract.yaml`.
