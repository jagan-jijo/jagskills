---
name: security-audit
description: "Comprehensive defensive security audit, vulnerability review, and attack-class hunting framework adapted from Cloudflare's security-audit-skill. Audits web protocols, authentication, API boundaries, multi-tenancy isolation, secrets, SSRF, injection, and resource exhaustion across services."
---

# Defensive Security Audit Framework

A systematic, source-first security audit and vulnerability review framework for web applications, APIs, worker daemons, and microservices.

A security candidate without a concrete affected principal, resource boundary violation, or reproducible outcome is not a confirmed finding. Always optimize for the smallest safe defensive fix.

## Required post-development gate

Run this audit, or the approved domain-specific security workflow, after every
development task. Report confirmed, needs-validation, and rejected findings to
the developer with exact locations and evidence. If the Cloudflare upstream
skill is unavailable, use this local baseline, say so, and record the manual
step needed to complete the audit. Never claim a security audit ran without
actual output.

The security audit is the final technical gate after backend work, content and
frontend changes, browser checks, and API integration checks. If the task produced
a build artifact or deployed/local build, audit the built surface as well as source
configuration. Website work also runs the SEO audit before this security handoff.

---

## 1. Audit Principles

1. **Defensive & Source-First**: Work from source code, configuration files, and schema models.
2. **Real Trust Boundaries**: Identify the caller, the untrusted input, the enforcement point, and the protected resource.
3. **Evidence or It Didn't Happen**: Every finding must specify the exact file and line number, the violated invariant, and the direct impact.
4. **Minimal Safe Remediation**: Propose targeted patches that fix the vulnerability without breaking architectural stability or existing functionality.

---

## 2. Core Attack Classes to Hunt

### A. Authentication & Session Integrity
- **JWT & Token Validation**: Strict signature algorithm verification (block `none` or asymmetric confusion), expiration check (`exp`), audience/issuer validation, and secret key rotation safety.
- **Session Management**: `HttpOnly`, `SameSite=Lax/Strict`, `Secure` flags on session cookies; proper revocation on logout; prevention of session fixation.
- **CSRF Protection**: Explicit CSRF token validation on state-changing methods (`POST`, `PUT`, `DELETE`, `PATCH`); verification of `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS`.
- **Passkeys / WebAuthn**: Strict origin and Relying Party ID (`RP ID`) matching over HTTPS.

### B. Tenancy & Data Isolation
- **Tenant Context Leakage**: Ensure every database query, document path, cache key, and background job explicitly filters by the active tenant ID or slug.
- **Cross-Tenant Horizontal Escalation**: Prevent tenant A from accessing, enumerating, or modifying tenant B's objects through predictable IDs or unverified foreign keys.
- **Working Tree / Path Boundaries**: Ensure file uploads, generated artifacts, and export archives are strictly constrained within tenant-specific directories using canonical path resolution (`os.path.realpath` / `Path.resolve()`) to prevent traversal.

### C. Injection & Parser Exploits
- **SQL / ORM Injection**: Verify parameterized queries; prohibit raw string formatting (`f"SELECT ... {input}"`) into SQL queries.
- **Template / HTML Injection (XSS)**: Prohibit unescaped template variables (`|safe` in Django/Jinja, `dangerouslySetInnerHTML` in React) without cryptographic sanitization.
- **Path Traversal**: Disallow unvalidated filenames (`../`) in file readers, writers, unpackers, and template loaders.
- **Command / Shell Injection**: Disallow `shell=True` in Python `subprocess`, or direct string concatenation into `exec`/`system`.

### D. SSRF & Network Boundaries
- **Unvalidated Outbound Requests**: For webhooks, PDF generators, or proxy fetchers, validate destination URLs against private IP blocks (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `127.0.0.0/8`, `169.254.169.254`).
- **Loopback & Internal Service Exposure**: Disallow requests targeting internal orchestrators or metadata endpoints unless behind strict allowlists.

### E. Secrets & Credential Storage
- **Zero Secrets in Code**: No API keys, database credentials, or secret keys committed to Git or hardcoded in templates.
- **Safe Fallbacks**: Reject insecure default keys (`"CHANGEME"`, `"dev-key"`) in production environments; fail fast at startup if critical secrets are missing.
- **Database Passwords & Salts**: Passwords stored using modern hashing (Argon2id, bcrypt, PBKDF2 with high iterations).

### F. Resource Exhaustion & Denial of Service
- **Payload & File Size Gates**: Enforce explicit maximum body sizes on JSON, form uploads, and multipart streams (`FILE_UPLOAD_MAX_MEMORY_SIZE`, `DATA_UPLOAD_MAX_MEMORY_SIZE`).
- **Rate Limiting**: Protect authentication endpoints, signup forms, password resets, and heavy processing APIs with IP and user-keyed rate limits.
- **Query & Compute Limits**: Enforce pagination limits (`max_limit`), query timeouts, and execution deadlines on long-running compute jobs.

---

## 3. Systematic Review Workflow

```text
1. RECONNAISSANCE   -> Map architecture, entrypoints, trust boundaries, auth gates, external dependencies.
2. ATTACK MAPPING   -> Identify high-risk surfaces (uploads, queries, webhooks, auth, tenant routing).
3. SOURCE AUDIT     -> Trace untrusted inputs from entrypoints to sinks across each attack class.
4. VERIFICATION     -> Confirm true positives with concrete code traces; eliminate false positives.
5. REPORT & REMEDY  -> Classify severity (Critical, High, Medium, Low), document impact, provide minimal diffs.
```

---

## 4. Severity Classifications

- **CRITICAL**: Remote Code Execution, unauthenticated privilege escalation, complete tenant bypass, hardcoded master production keys.
- **HIGH**: Authenticated cross-tenant data leakage, SQL injection, stored XSS, SSRF to private infrastructure, broken access controls on sensitive resources.
- **MEDIUM**: Missing CSRF on state-changing actions, permissive CORS headers, missing rate limits on sensitive endpoints, verbose error traces disclosing environment details.
- **LOW / HYGIENE**: Missing security headers (CSP, HSTS, X-Content-Type-Options), weak password policies, dependency version deprecations, theoretical denial of service.
