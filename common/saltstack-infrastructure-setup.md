---
name: saltstack-infrastructure-setup
description: "Use when designing, generating, or maintaining SaltStack infrastructure-as-code for masters and minions. Builds the exact /srv/salt/main/pillar and /srv/salt/main/states layout, OS/server/service pillars, Jinja files, top files, master_guard custom module, scheduled highstates, Ubuntu/Windows states, validation, and operator-run apply commands. Never applies states automatically."
---

# SaltStack Infrastructure Setup

This is the single infrastructure skill for SaltStack. It generates a
production-oriented, version-controlled tree for Salt masters and minions while
keeping the user's exact layout and state-writing style.

**Default is generate and validate only.** Never run `state.apply`, restart a
service, change a master/minion, accept keys, or modify production infrastructure
without explicit user confirmation. Always give the operator the exact command
to run and let them decide.

## Non-negotiable layout

Use the singular directory name `pillar` exactly as below:

```text
/srv/salt/main/
├── README.md
├── pillar/                         # pillar root; data and secrets
│   ├── top.sls
│   ├── ubuntu/
│   │   ├── <ubuntu-minion-id>.sls   # exact server-specific filename
│   │   ├── users.sls               # shared Ubuntu users
│   │   ├── service_a.sls            # shared service values
│   │   ├── service_b.sls            # shared service values
│   │   └── database.sls             # optional database values
│   └── windows/
│       └── <windows-minion-id>.sls  # exact server-specific filename
└── states/                         # file root; executable state logic
    ├── top.sls
    ├── _modules/
    │   └── master_guard.py
    ├── files/                      # Jinja/config assets by service
    │   └── <service>/*.jinja
    ├── ubuntu/
    │   ├── salt-master.sls
    │   ├── salt-minion.sls
    │   ├── salt-minion-schedule.sls
    │   ├── database.sls
    │   ├── service_a.sls
    │   └── service_b.sls
    └── windows/
        ├── salt-minion.sls
        ├── service_a.sls
        └── service_b.sls
```

Do not silently rename `pillar` to `pillars`, move `files/`, or flatten the
OS directories. `salt://files/...` is resolved from the `states` file root.
Server-specific pillar filenames are the exact discovered minion ID followed by
`.sls`. The placeholders above are replaced during generation; never create a
generic `servername.sls` file.

## Execution contract when invoked

### 1. Inspect before writing

Discover, read-only:

```bash
salt --version
salt-call --version
test -f /etc/salt/master && sed -n '1,240p' /etc/salt/master
ls -la /etc/salt/master.d /etc/salt/minion.d 2>/dev/null || true
ls -la /srv/salt/main /srv/salt/main/pillar /srv/salt/main/states 2>/dev/null || true
systemctl is-active salt-master 2>/dev/null || true
systemctl is-active salt-minion 2>/dev/null || true
```

Also inspect existing Salt trees, `file_roots`, `pillar_roots`, `top.sls`,
custom modules, formulas, secret renderers, minion master lists, and git status.
Do not assume Ubuntu paths, Salt version, package names, master addresses, or
Windows configuration paths. Preserve working project conventions.

If `/srv/salt/main` is not writable, stop and report the exact permission issue;
do not silently use `sudo`, another root, or a temporary directory. The operator
can choose where the generated tree is staged.

### 2. Merge without destroying infrastructure

- Create missing directories and files.
- Never overwrite an existing file silently.
- If an existing file differs, write a short conflict report and stop on that
  file; do not merge secrets or guess which version is authoritative.
- Reuse existing templates, formulas, modules, pillars, and secret backends.
- Put new values in the existing pillar/secret system, not a second config path.
- Never write passwords, private keys, API tokens, certificates, cookies, or
  connection strings containing credentials.

### 3. Generate and validate only

Generate the tree, master-root configuration, runbook, states, and templates.
Run syntax/compile/show checks only. Never execute a state as part of setup.

### 4. Report and hand control to the operator

Return:

```text
Created files
Skipped existing files
Conflicts requiring review
Secret values intentionally omitted
Validation commands run and results
MCP/secret backend assumptions
Exact dry-run commands
Exact apply commands (not executed)
Service-specific rollout or migration notes
```

## Master roots

The master must point the two roots at the exact directories:

```yaml
# /etc/salt/master.d/main-roots.conf
file_roots:
  base:
    - /srv/salt/main/states

pillar_roots:
  base:
    - /srv/salt/main/pillar
```

Generate this as a managed configuration state or a reviewed `.example` file,
depending on the existing master ownership. Do not overwrite `/etc/salt/master`
if the project already manages it another way. A root change requires an
operator-approved master restart; the skill only reports that command:

```bash
sudo systemctl restart salt-master
```

## Pillar organization

Pillar contains data, not state logic. Keep shared values in service files and
server overrides in minion-specific files. The same key must have one owner.

### Pillar top file

Write `/srv/salt/main/pillar/top.sls` with compound/list matchers explicitly
declared. The requested active shape is:

```yaml
base:
  'G@os:Windows':
    - match: compound
    - windows.salt-minion
    # Enable only after the corresponding state exists:
    # - windows.service_a
    # - windows.service_b

  'G@os:Ubuntu':
    - match: compound
    - ubuntu.salt-minion
    - ubuntu.salt-minion-schedule
    # Enable service states only after their files exist:
    # - ubuntu.service_a
    # - ubuntu.service_b
    # - ubuntu.database
```

Only activate entries whose files or formulas are present. A top file must not
reference imaginary states. Preserve the user's commented rollout switches.

### Per-server and service pillars

Use this pattern, substituting each placeholder with the discovered exact minion
ID:

```yaml
# /srv/salt/main/pillar/ubuntu/<ubuntu-minion-id>.sls
# Server-specific non-secret overrides only.
minion:
  id: "<ubuntu-minion-id>"
  roles:
    - <role>

# /srv/salt/main/pillar/windows/<windows-minion-id>.sls
minion:
  id: "<windows-minion-id>"
  roles:
    - <role>
```

```yaml
# /srv/salt/main/pillar/ubuntu/users.sls
users:
  # Define accounts here only when the project has approved values.
  # Passwords/SSH keys come from the existing encrypted secret backend.
  <user_name>:
    shell: /bin/bash
    groups: []
    sudo: false
```

Do not create fake passwords or `CHANGE_ME` credentials in active pillar. For a
new machine, discover its real minion ID and create
`/srv/salt/main/pillar/<os>/<REAL_MINION_ID>.sls`. Replace the placeholder with
that exact ID; never create a generic `servername.sls` file.

## State-writing standard

Every state follows this shape:

1. Header comments: purpose, target OS, pillar contract, apply/dry-run command.
2. Jinja variables near the top with safe defaults and explicit validation.
3. Descriptive state IDs; IDs remain stable after deployment.
4. Small, idempotent resources with explicit `require`, `watch`, `onchanges`, or
   `unless` relationships.
5. Templates under `states/files/<service>/`, referenced as `salt://files/...`.
6. No secrets in comments, source URLs, command lines, logs, or state IDs.
7. No broad `cmd.run` when a native Salt state exists.
8. No unbounded `pkg.latest` in production unless explicitly requested; prefer a
   pillar-controlled version or `pkg.installed`.
9. Do not use `skip_verify: True` for downloads without an explicit, reviewed
   exception and a documented reason. Prefer `source_hash`.
10. Comments explain operational reasoning, not obvious YAML syntax.

Example state header:

```jinja
# /srv/salt/main/states/ubuntu/service_a.sls
# Install, configure, and supervise one operator-approved service.
#
# IMPORTANT: replace the service name and pillar contract with discovered values.
# Keep authentication/bootstrap phases explicit when the service requires them.
#
# Dry-run: salt '<minion>' state.apply ubuntu.service_a test=True
```

## Required core files

The setup skill generates these files when missing. Existing files win.

### State top file

`/srv/salt/main/states/top.sls`:

```yaml
base:
  'G@os:Ubuntu':
    - match: compound
    - ubuntu.salt-minion
    - ubuntu.salt-minion-schedule
    # Enable only generated, reviewed service states:
    # - ubuntu.service_a
    # - ubuntu.service_b
    # - ubuntu.database

  'G@os:Windows':
    - match: compound
    - windows.salt-minion
    # - windows.service_a
```

The generator comments states that are not present instead of producing a
broken highstate. It keeps the user's requested rollout order visible.

### Master guard module

`/srv/salt/main/states/_modules/master_guard.py`:

```python
"""Run scheduled states only for approved master connections."""

import logging

log = logging.getLogger(__name__)
__virtualname__ = "master_guard"


def __virtual__():
    """Expose this module to Salt."""
    return __virtualname__


def _active_master():
    """Return the single master for this minion object, if unambiguous."""
    master = __opts__.get("master")
    if isinstance(master, (list, tuple)):
        return master[0] if len(master) == 1 else None
    return master


def highstate(allowed_masters=None, **kwargs):
    """Run state.apply only when this connection belongs to an allowed master."""
    if isinstance(allowed_masters, str):
        allowed_masters = [allowed_masters]
    allowed_masters = allowed_masters or []

    active_master = _active_master()
    if active_master not in allowed_masters:
        comment = (
            "Skipping highstate: connection to {!r} is not in {}".format(
                active_master, allowed_masters
            )
        )
        log.debug(comment)
        return comment

    return __salt__["state.apply"](**kwargs)
```

The module is synced before any schedule references it. The allowed master list
must come from reviewed pillar/configuration, never a guessed address.

### Ubuntu scheduled highstate

`/srv/salt/main/states/ubuntu/salt-minion-schedule.sls`:

```jinja
# Hourly highstate; only the approved master connection may run it.
{% set allowed_masters = salt['pillar.get'](
    'salt_schedule:allowed_masters',
    []
) %}

sync_master_guard_module:
  saltutil.sync_modules

remove_legacy_highstate_schedule:
  schedule.absent:
    - name: highstate

minion_schedule_config:
  file.managed:
    - name: /etc/salt/minion.d/schedule.conf
    - user: root
    - group: root
    - mode: '0600'
    - contents: |
        # This file is managed by Salt. Do not edit by hand.
        schedule:
          master_highstate:
            function: master_guard.highstate
            kwargs:
              allowed_masters: {{ allowed_masters | json }}
            minutes: 60
            splay: 120
            jid_include: true
            maxrunning: 1
            enabled: true
    - require:
      - saltutil: sync_master_guard_module

restart_salt_minion_for_schedule:
  cmd.run:
    - name: systemd-run --on-active=60s --description='Reload salt-minion schedule' systemctl restart salt-minion
    - onchanges:
      - file: minion_schedule_config
```

The delayed restart prevents the state that writes `schedule.conf` from killing
its own highstate. A Windows schedule needs a separate Windows-specific state;
do not copy the systemd command to Windows. An empty allowed-master list keeps
the schedule inert until an operator supplies reviewed values in pillar.

### Windows Salt Minion MSI state

`/srv/salt/main/states/windows/salt-minion.sls`:

```jinja
# Salt Minion update for Windows — MSI-based; no Chocolatey or PS script file.
{% set salt_version = salt['pillar.get']('salt_minion:version', '3007.13') %}
{% set msi_name = 'salt-' ~ salt_version ~ '-windows-amd64.msi' %}
{% set software_dir = 'C:\\Program Files\\Salt Project\\Salt\\salt-software' %}
{% set msi_path = software_dir ~ '\\' ~ msi_name %}
{% set msi_url = salt['pillar.get'](
    'salt_minion:windows:msi_url',
    'https://packages.broadcom.com/artifactory/saltproject-generic/onprem/'
    ~ salt_version ~ '/' ~ msi_name
) %}

"{{ software_dir }}":
  file.directory:
    - makedirs: True

salt-minion-msi:
  file.managed:
    - name: {{ msi_path }}
    - source: {{ msi_url }}
    - source_hash: {{ salt['pillar.get']('salt_minion:windows:source_hash', '') }}
    - makedirs: True
    - require:
      - file: "{{ software_dir }}"

salt-minion-install:
  cmd.run:
    - name: 'msiexec /i "{{ msi_path }}" /qn /norestart'
    - unless: >-
        if (
          Get-ItemProperty
            "HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\*"
            -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like "*Salt Minion*" -and $_.DisplayVersion -eq "{{ salt_version }}" }
        ) { exit 0 } else { exit 1 }
    - shell: powershell
    - require:
      - file: salt-minion-msi
```

If the Salt version does not support an empty `source_hash`, generate a
review-blocking placeholder and require the operator to add the verified hash;
do not silently fall back to `skip_verify: True`.

### Generic service state

For `/srv/salt/main/states/<os>/service_a.sls`, derive the package, service,
configuration, and rollout values from a namespaced pillar map. Keep the state
portable by using the target OS's native Salt modules:

1. Validate required pillar keys and fail before changing the host.
2. Configure an approved repository only when the project requires one.
3. Install a pinned package or declared version.
4. Render `salt://files/service_a/<config-file>.jinja` with a managed file state.
5. Reload/restart only when the rendered configuration changes.
6. Enable and supervise the service with an explicit health check when available.
7. Keep migrations, destructive cleanup, rollback, and one-time bootstrap steps
   as separately reviewed states or operator commands.

Use the same pattern for `service_b.sls`, `database.sls`, or another discovered
service. Do not bake a product name, host list, repository URL, package name, or
service account into this generic skill. Authentication/bootstrap phases must be
represented as explicit pillar-controlled phases, with secrets supplied by the
approved backend and never committed to the generated tree.

For package discovery, use a deterministic pillar path or an explicit, bounded
file glob. Never infer a product from an organization-specific directory name,
stop an unrelated process, or run a build as part of normal highstate.

## Pillar examples

### Generic service pillar

`/srv/salt/main/pillar/ubuntu/service_a.sls`:

```yaml
service_a:
  package:
    name: <package-name>
    version: <approved-version>
  service:
    name: <service-name>
    enabled: true
  config:
    source: salt://files/service_a/<config-file>.jinja
    destination: /etc/<service-name>/<config-file>
  rollout:
    healthcheck: false
    bootstrap_phase: initial
```

Replace placeholders with values discovered from the target project. Keep
credentials, tokens, private keys, and other secret fields in the approved
encrypted/secret pillar mechanism; never place example passwords in active
pillar.

### Server-specific pillar

`/srv/salt/main/pillar/ubuntu/<ubuntu-minion-id>.sls`:

```yaml
minion:
  id: "<ubuntu-minion-id>"
  roles:
    - <role>

service_a:
  enabled: true
  config_overrides: {}
```

The Windows equivalent uses the same naming convention under
`pillar/windows/<windows-minion-id>.sls`. Server files contain non-secret
overrides only.

## Master/minion bootstrap runbook

The skill writes this sequence into `/srv/salt/main/README.md` and returns it in
the final report:

```text
1. Review the generated diff and resolve all conflicts/placeholders.
2. Configure master file_roots/pillar_roots and restart salt-master manually.
3. Confirm keys and master/minion connectivity; do not auto-accept unknown keys.
4. Compile/show top files and target states without applying them.
5. Apply the Salt minion bootstrap state to one canary minion.
6. Apply shared OS/service states to the canary; inspect changes and logs.
7. Run any service-specific bootstrap or migration as a separately reviewed
   phase, with verification between phases.
8. Expand by explicit target list/batch only after canary verification.
9. Keep rollback commands and the last known-good git revision recorded.
```

## Validation commands (safe; no state changes)

Run only if the required Salt binaries and roots are available:

```bash
salt-call --local \
  --file-root=/srv/salt/main/states \
  --pillar-root=/srv/salt/main/pillar \
  state.show_top

salt-call --local \
  --file-root=/srv/salt/main/states \
  --pillar-root=/srv/salt/main/pillar \
  state.show_sls ubuntu.service_a

salt-call --local \
  --file-root=/srv/salt/main/states \
  --pillar-root=/srv/salt/main/pillar \
  saltutil.sync_modules

python -m py_compile /srv/salt/main/states/_modules/master_guard.py
```

`state.show_*` and `py_compile` do not apply states. If local Salt cannot render
Windows states, report that limitation and validate them on a Windows-capable
Salt environment before applying.

## Operator commands (show, never run automatically)

Provide target-specific commands based on discovered minion IDs. Examples:

```bash
# Preview one canary state.
sudo salt '<ubuntu-minion-id>' state.apply ubuntu.service_a test=True

# Apply only after the operator reviews the preview.
sudo salt '<ubuntu-minion-id>' state.apply ubuntu.service_a

# Windows canary.

# Explicit batch after canary validation.
```

Never replace `<state-name>` or target expressions with guesses. Do not run
these commands during skill setup. State application, key acceptance, service
restart, database changes, and production rollout remain operator decisions.

## Completion report

```text
Salt version/config detected
Target root: /srv/salt/main
Files created
Files skipped because they already existed
Conflicts requiring review
Pillar secrets omitted / secret backend used
Master and minion roots detected
Validation commands executed + output tails
Validation unavailable and why
Dry-run commands (not executed)
Apply commands (not executed)
Service-specific bootstrap/migration phases (if any; not executed)
Rollback/recovery notes
```
