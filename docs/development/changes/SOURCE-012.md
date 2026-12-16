# SOURCE-012 Resolve and build with exact package-scoped USE flags

Recorded 16 December 2026. Package tweaks supported the compiler, optimisation, linker and compile jobs. Resolve requested USE flags for the exact source package. For an isolated build, check the dependency plan before running build phases.

An opposing administrator decision or ignored flag is reported as a conflict.

The resolver installed the conditional dependency. Direct builds waited for it, rejected opposing policy, and kept make.conf byte-identical. [Raw terminal output](evidence/kat-final-source/use.log)

Revert the project change and reinstall the previous downstream payload.
