# CONFIG-002 Configure adaptive resource limits and approved compiler recovery

Recorded 16 December 2026. The wizard exposed package mode, output style and recovery mode. A partial update reset other managed values. An advanced prompt sets memory, temperature and compiler recovery preferences. A partial update merges explicit options.

Configuration continues to use the existing managed make.conf block.

`scripts/testing/portage-stage config` passed. Portage read the new settings and retained the existing package mode, recovery and binary prompt threshold. [Raw terminal output](evidence/kitty-config-resources/transaction.log)

Revert the project commit that introduced this record.
