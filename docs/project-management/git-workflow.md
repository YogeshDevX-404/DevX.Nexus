# DevX.Nexus Git Workflow

## Repository State

- Current branch: `main`
- Existing remote branches: none observed
- Existing local feature branches: none observed
- Protected branch merging: requires explicit user authorization
- Repository setup: Git repository exists, but only `main` was observed

## Branch Model

- Feature branches: cut from `develop`, merge into `develop` after QA passes.
- Release branches: cut from `develop`, merge into `main`, then back into `develop`.
- Hotfix branches: cut from `main`, merge into both `main` and `develop`.
- Bugfix branches: use `bugfix/BUG-###-slug` and merge after QA and completion gate.

Branch naming:

- `feature/TASK-###-slug`
- `bugfix/BUG-###-slug`
- `hotfix/BUG-###-slug`
- `release/x.y.z`

No feature branch may merge without linked completion and QA evidence.

## Branch Register

| Branch | Task/Bug | Base | Status | QA Decision | Notes |
|---|---|---|---|---|---|
| `develop` | Project workflow base | `main` | Planned | Not tested | Creation requires explicit authorization |
| `feature/TASK-001-project-foundation` | TASK-001 | `develop` | Planned | Not tested | DB, app setup, migrations, environment |
| `feature/TASK-002-auth-rbac` | TASK-002 | `develop` | Planned | Not tested | Login and authorization |
| `feature/TASK-003-api-validation-errors` | TASK-003 | `develop` | Planned | Not tested | Shared validation/error envelope |
| `feature/TASK-004-company-settings` | TASK-004 | `develop` | Planned | Not tested | Admin settings and upload |
| `feature/TASK-005-products` | TASK-005 | `develop` | Planned | Not tested | Goods/services CRUD |
| `feature/TASK-006-customers` | TASK-006 | `develop` | Planned | Not tested | Buyer CRUD/search |
| `feature/TASK-007-stock-movements` | TASK-007 | `develop` | Planned | Not tested | Audit movements and low stock |
| `feature/TASK-008-calculation-engine` | TASK-008 | `develop` | Planned | Not tested | Paise, tax, rounding, words |
| `feature/TASK-009-invoice-draft-api` | TASK-009 | `develop` | Planned | Not tested | Draft create/edit/list/detail |
| `feature/TASK-010-invoice-issue` | TASK-010 | `develop` | Planned | Not tested | Number, snapshots, totals, stock |
| `feature/TASK-011-invoice-cancel` | TASK-011 | `develop` | Planned | Not tested | Cancel and stock return |
| `feature/TASK-012-invoice-pdf` | TASK-012 | `develop` | Planned | Not tested | A4 snapshot PDF |
| `feature/TASK-013-dashboard` | TASK-013 | `develop` | Planned | Not tested | Summary and recent/low stock |
| `feature/TASK-014-frontend-foundation` | TASK-014 | `develop` | Planned | Not tested | React shell/navigation/forms |
| `feature/TASK-015-search-filter-polish` | TASK-015 | `develop` | Planned | Not tested | Search/filter/responsive UI |
| `feature/TASK-016-seed-and-reference-invoice` | TASK-016 | `develop` | Planned | Not tested | Acceptance seed and reference PDF |
| `feature/TASK-017-verification-and-docs` | TASK-017 | `develop` | Planned | Not tested | Tests, README, env, backup |

## Pull Request Template

**Title:** `TASK-###: <title>`

Checklist:

- [ ] Completion report is linked.
- [ ] Test commands and relevant output are listed.
- [ ] QA decision is recorded.
- [ ] Branch is up to date with its base.
- [ ] No open Critical, High, or Medium bug is linked.
- [ ] Every acceptance criterion is checked.
- [ ] Observations are linked to bugs or follow-up tasks.

## Merge Recommendations

Do not recommend merge until:

- Latest QA decision is PASS or PASS WITH OBSERVATIONS.
- Every acceptance criterion is checked.
- No linked Critical, High, or Medium bug remains open.
- The branch is up to date with `develop`.
- Test evidence is recorded in the completion report and QA report.

Merging into `develop` or `main` requires explicit user authorization. No branch creation or merge was performed for this planning session.
