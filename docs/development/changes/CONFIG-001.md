# CONFIG-001 Configure native KAT preferences

Recorded 13 December 2026. Project commit subject is “Add the Kitty first-boot preference CLI”.

`kitty/config/kitty-config` previews or writes KAT package mode, progress, recovery and binary recommendation preferences. The optional terminal wizard asks for each setting. Apply uses an atomic managed block in make.conf or a named drop-in if make.conf is a directory. Other settings remain in place. Separate root and apply options allow isolated staging. No kernel symbols changed.

`scripts/testing/portage-stage config` passed the wizard answers, verified an existing CFLAGS line and used Portage to read all written values. Reapplying replaced the single managed block. No host configuration was changed. [Raw stage evidence](evidence/kitty-config/stage.log)

Roll back by removing the managed block or the drop-in. Unsupported policy fields remain unchanged.
