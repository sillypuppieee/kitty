# Kitty package manager issues

- The offline single-package install and removal passed following storage cleanup. Real package builds, interrupted-merge recovery and benchmarks remain pending.
- The upstream dependency suite skipped 166 cases. The baseline does not certify the emerge test suite or installed-system behavior.
- Lifecycle events expose observed start and finish only. Resolver decisions, download progress, build stages, durable logging and crash recovery are outstanding. A killed process may have only a start event.
- The smoke test reads host metadata to display the existing profile and kernel. Fixture runs require package moves to be disabled and use a synthetic local repository with fetching disabled.
- Preview 1's staged resolver used the upstream in-process fallback. A real-machine or VM validation is still needed for forked resolution and interactive TTY rendering. Current counts measure equal package jobs, with no build-time or resource estimate.
- Cross-hardware timing tiers have synthetic regression tests and still need real benchmark data from comparable physical machines. The sandbox reported storage as unknown.
- Recovery currently diagnoses from bounded build-log output and exit status. Kernel evidence, thermal telemetry, missing-USE repair and automated compiler fallback remain open.
