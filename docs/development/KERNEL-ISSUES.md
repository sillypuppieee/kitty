# Kernel issues and limitations

- Shell DNS failed for kernel.org. Offline metadata and local archive verification work. Live CLI fetching remains unverified.
- The project root's metadata mount does not expose an operational Git repository. The nested reference and kernel repositories have working Git operations.
- The first VM configuration was rejected because the VirtIO and relocatable prerequisites were missing. The first generic checks exposed stale Kconfig auto.conf data and the renamed AMD P-state symbol. The pipeline now syncs Kconfig before reading the release and verifies the applied symbols.
- The host exposes no /dev/kvm. Tests use TCG. Physical graphics, wireless association, UEFI, suspend and the Secure Boot trust chain remain to be validated.
- Rust kernel builds, LTO/CFI builds, physical performance tests, broader KUnit and kernel selftests, continued job adaptation, and production release/signing are open.
- The sandbox prohibited binding a GnuPG agent socket during the local cache signature test. The cache uses OpenSSL Ed25519 detached signatures. This path passed acceptance and rejection tests with an ephemeral test key. Upstream source verification continues to use OpenPGP.
