# DIFF-002 Compare installed kernel and package configuration metadata

Recorded 16 December 2026. System snapshots tracked package identifiers, repositories and selected files. Report kernel releases, hashed per-package settings and active modification identities as system changes.

The original schema remains readable. Report values remain hashed for configuration and build metadata.

The fixture detected an added kernel, a changed USE setting and a deactivated tweak. The comparison output kept the configuration value private. [Raw terminal output](evidence/kitty-diff-v1/comparison.log)

Revert the project commit and use the preserved earlier stage or release.
