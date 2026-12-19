# Kitty V1 engineering scope

Kitty is a personal source-based Gentoo derivative. A minimal terminal installation must support ordinary ebuilds, USE flags, profiles, OpenRC and the existing Portage database. The ThinkPad E14 Gen 3 AMD is the first hardware target. Keep personal desktop choices optional.

## Acceptance criteria

- Boot a development image, configure package policy at first boot and demonstrate that the installed package manager reads the selected values.
- Install and remove software through KAT. Preserve emerge compatibility and make source selection, build estimates, repository provenance and recovery decisions inspectable.
- Prepare and edit package source, export portable [KAT modifications](KAT-FORMAT.md), build and test them, and track the installed result through updates. An incompatible change must leave the working installation available.
- Compare systems, source trees and modifications. Archive broken software before replacement and demonstrate independent recovery when KAT cannot run.
- Keep signed inputs, source revisions, configurations, logs and checksums for each acceptance result. Distinguish staged installations, RAM-based boots, persistent target boots and physical tests.

The [roadmap](MASTER-ROADMAP.md) separates the remaining V1 work from later experiments. See the [feature matrix](FEATURE-MATRIX.md) for measured progress.
