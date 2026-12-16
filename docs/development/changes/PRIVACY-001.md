# PRIVACY-001 Keep local instructions and credentials out of publishable history

Recorded 16 December 2026. The current repository tracked the local instructions file in earlier commits. Keep local instructions and credential paths ignored and produce a separate history export with private paths filtered from every commit.

The existing local branch keeps its commit history. The sanitized bundle preserves the current public tree and rewrites affected ancestry.

The bundled branch reconstructed the exact public tree. The per-commit path scan and common credential-pattern audit passed. [Raw terminal output](evidence/kitty-public-history/preview.log)

Revert the project commit or use the preserved previous package and source.
