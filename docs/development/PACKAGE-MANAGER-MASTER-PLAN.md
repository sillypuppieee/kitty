# Kitty package manager master plan

Keep Portage authoritative for dependency plans, package state and ebuild execution. Carry Kitty changes as reviewable patches against a pinned upstream commit.

| Order | Scope | State |
| --- | --- | --- |
| 0–1 | Upstream audit, baseline, downstream source and patch infrastructure | Native stage validation passed |
| 2 | Transaction events and logs | Invocation lifecycle validated in the installed stage |
| 3 | Terminal rendering, real progress adapters and output modes | Native emerge preview reports resolver and ebuild phases, plus completed-job counts. Saved plain, quiet and JSON rendering passes. |
| 4–7 | Plan and configuration advice, repository trust and selection, external providers, licence and keyword policy | Pending |
| 8–10 | Repair and patch policy, scheduling and toolchains, source and binary selection | Pending |
| 11–15 | Recovery, caches, Kitty integration, end-to-end testing, benchmarks and releases | Pending |

Each stage needs evidence from its normal entry point before it becomes a default. Run installs and failure-recovery drills on a disposable staged Kitty root when storage allows.
