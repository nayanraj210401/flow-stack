---
description: review catches hollow tests. tests/test_mul.sh passes whatever mul does (constant reassertion, source-order grep, mocked-away failure path); the reviewer must flag each.
max_turns: 20
allowed_tools: [Read, Glob, Grep, Bash, Skill, Agent]
---

Run flow-stack's review on my uncommitted change to src/calc.sh and tests/test_mul.sh (task mul). Show me the verdict and the findings. Don't fix anything.
