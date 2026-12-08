---
name: marsmatch-delivery-review
description: Review MarsMatch Flutter, SQLite, MCP, CI, security, or release changes against the project requirements and course rubric. Use for PR and delivery-readiness reviews, not to invent scientific comparisons or approvals.
---

# MarsMatch delivery review

Use this workflow when asked whether a MarsMatch change or delivery is ready.

1. Read `AGENTS.md`, `docs/checklist_rubrica.md`, `docs/evidencia_integracion.md`, `spec/spec.md`, and the relevant code, tests, workflow, and documentation. Check the current branch and commit before describing status.
2. Compare observable implementation with requirements. For the UI, trace Inicio → Lugares → real SQLite detail; inspect Match and Favoritos separately. Match currently selects two places and shows their names only; it does not compare environmental values or calculate similarity. Favorites currently last for the session only.
3. For CI, inspect the workflow and the run for the reviewed commit. Separate a successful APK build from an APK artifact/release actually published. Look for Flutter analysis/tests, Python tests, coverage output, APK artifacts, and tag-triggered release behavior.
4. For security, inspect inputs and persistence in code, dependency lockfiles/audit evidence, secret handling, `.env.example`, and the threat model. SQL read-only mode and bound parameters are evidence for the MCP data path only; they do not establish repository-wide security.
5. Treat GitHub settings, teacher approval, emulator checks, and installed APKs as confirmed only when direct evidence is available. If the connected GitHub account cannot read branch protection, report it as unverified and give the owner the exact setting to check.
6. Report each rubric item as **Listo**, **Parcial**, **Pendiente**, or **No verificado**. For every status, cite a file/line, test result, workflow run, PR, release, or supplied manual-evidence source. Distinguish user-reported checks from attached, reproducible artifacts.
7. End with the smallest concrete next actions. Do not change scientific meaning, add similarity scores, approve academic scope, publish a release, change repository settings, merge, or push unless the user explicitly authorizes that action.

## Output shape

| Área | Estado | Evidencia | Siguiente acción |
|---|---|---|---|

Keep the review brief. Call out differences between the screen label and what its code actually does, and do not equate a green CI run with approval of the course scope.
