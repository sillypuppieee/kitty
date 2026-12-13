# SOURCE-004 Scoped building concurrency and override-only modifications

Recorded 13 December 2026. Native source commit `c34803d`. Previously a registered modification required a text patch and could affect source only. A .kat may now specify a validated integer `[build] make_jobs` from 1 through 256, with or without a text patch. Both the isolated package builder and normal KAT honor it. KAT uses a package-private settings instance, reports the override in its plan and retains Portage's stricter temporary serial retry when required.

The installed fixture used an override-only bundle. The caller supplied `MAKEOPTS=-j8` and the resulting package recorded `-j3`. Its source output stayed at the original baseline. A rejected version was reported directly without invoking build-recovery logic. No make.conf or kernel configuration changed. [Raw native test](evidence/kat-overrides/transaction.log)

Revert the native commit and omit patch 0010 to roll back the schema support. Compiler, linker, optimisation flags and dependency-changing USE overrides remain pending.
