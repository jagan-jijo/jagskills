# SaltStack Infrastructure Skill Design

## Goal

Add one reusable jagskills skill that generates and validates a SaltStack
master/minion tree without applying states automatically.

## Required layout

```text
/srv/salt/main/
├── pillar/
│   ├── top.sls
│   ├── ubuntu/
│   │   ├── <ubuntu-minion-id>.sls
│   │   ├── users.sls
│   │   ├── service_a.sls
│   │   ├── service_b.sls
│   │   └── database.sls
│   └── windows/
│       └── <windows-minion-id>.sls
└── states/
    ├── top.sls
    ├── _modules/master_guard.py
    ├── files/<service>/*.jinja
    ├── ubuntu/
    │   └── service_a.sls
    └── windows/
        └── service_a.sls
```

Server-specific pillar files use the exact discovered minion ID, replacing the
placeholders above. The skill also generates a short runbook with master
configuration, validation-only commands, explicit apply commands, rollback
guidance, and service-specific bootstrap phases when the target requires them.

## Execution contract

1. Inspect existing Salt configuration, roots, versions, minions, pillars,
   states, formulas, secret backends, and current git state.
2. Create or merge the tree; never overwrite existing files silently.
3. Generate placeholders, not credentials. Preserve existing secret handling.
4. Compile/show states locally where possible; do not execute states or restart
   services.
5. Return created/skipped/conflicting files and exact commands for the operator
   to review and run manually.

## State conventions

- `pillar/` and `states/` remain separate roots.
- OS and service boundaries are explicit: `ubuntu.*`, `windows.*`, and
  `states/files/<service>/`.
- SLS files use descriptive IDs, Jinja variables near the top, comments for
  operational reasoning, explicit requisites, and idempotent guards.
- Scheduled highstates call `master_guard.highstate` and allow-list masters so
  multi-master minions do not run duplicate jobs.
- `skip_verify: True`, unpinned latest packages, raw secrets, and destructive
  commands are never generated without an explicit documented exception.

## Verification

Validate YAML/frontmatter, Salt Jinja rendering, state/pillar top files,
master-guard syntax, secret scans, and `state.show_*` output. Report commands
that could not run because Salt or a target minion is unavailable.
