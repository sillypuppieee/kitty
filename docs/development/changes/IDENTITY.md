# KITTY-ID-001 — Distro and kernel identity

- Recorded at 2026-12-13T14:19:35Z.
- Workspace commits `d2edf84bb25ecc2912fdac224400768f5a5bb311` and `a0dade60601851525d28f702f7823099b816976d`.
- Downstream source commit `7a1b76d1ad1f1a76797d9b79ba53b2a60be2b6e1` on a worktree derived from pristine signed-source import `d289ca2f63765ef56ae39e79ca66cb92b980cfff` and the diagnostic patch.
- The [structured record](identity.json) lists values, dependencies and validation evidence. The [compatibility review](../../../kernel/documentation/IDENTITY.md) covers language tooling, package management and gaming runtimes.

| Interface | Original | Current identity trial | Reason |
| --- | --- | --- | --- |
| Initial boot console | Linux banner | `Kitty kernel 7.3.8` | Expose verified kernel version under the distro's chosen name. |
| Kernel release string | `7.3.8-kitty.2` for the equivalent Kitty revision | `7.3.8` | Remove Git and downstream suffixes from uname -r. The revision remains in the build manifest. |
| Distro metadata | Inherited from the userspace base | `NAME=Kitty`, `PRETTY_NAME=Kitty`, `ID=kitty` | Present a stable independent distro identity through the usual interface. |
| UTS and canonical ABI | `Linux` | `Linux` | GNU host detection failed with a simulated Kitty sysname. Portage and runtimes also use Linux-specific branches. |
| Console and evidence | Boot-stage serial logs | Complete raw guest serial file, separate emulator output, and optional ThinkPad VGA screenshot | Preserve the full transcript and provide a visual milestone without using it as the validation source. |

The numerical release shares the default module directory with other builds of that release. Keep variants in isolated roots or select the image and module directory together. Source rollback is removing the second patch from the optional identity series. Build rollback is selecting the previous kernel and modules or passing `--no-kitty-identity`. Distro rollback is removing or replacing the staged branding overlay in the test root.

The GNU config.guess simulation is recorded in the [compatibility transcript](../../../build/kernel/thinkpad-audit/identity-compatibility.log). Runtime pass results are recorded separately as they become available.

## VM validation and ThinkPad default

The minimal identity candidate booted and its four archive checksums passed. QEMU reported the branded announcement, numerical 7.3.8, and a matching os-release while libc uname continued to report Linux. The [complete raw serial stream](evidence/identity-serial.log) was copied byte-for-byte. The [raw compatibility probe](evidence/identity-compatibility.log) shows that the numerical release works with a Linux UTS name, and that GNU host detection fails when only that name becomes Kitty.

Commits `015b1a993853f147d05d35c2fce6b95e843defe6` and `9f1a0ebc009bcbd1f48bdb7cb2ea922c129a7759` made this probe reproducible and set the ThinkPad CLI default after the interface pass. The old default was suffix-bearing except with `--kitty-identity`. The new ThinkPad default selects the numerical release. Use `--no-kitty-identity` to select the old form. This validation covered the ABI edge and release presentation. Individual desktop and gaming workloads remain separate tests.

## KITTY-ID-002 — Early fallback hostname

- 2026-12-13T14:30:14Z, commit `f1f744ef598518dd76841c489a96a4b4e9c5b232`. Changed kernel/scripts/kitty-kernel and kernel/tests/guest-init.c.
- The imported config supplied `CONFIG_DEFAULT_HOSTNAME="gentoo"`. For identity-enabled configs the fallback is now `"kitty"`, unless the caller explicitly requests another valid value in a fragment. Userspace can set the device hostname during normal startup.
- The test initramfs records the resolved Kconfig value and verifies the early uname node name before userspace policy changes it. The previous numeric VM boot validated distribution and release separately. The full ThinkPad run validates the new fallback.
- Roll back the fallback independently with an explicit CONFIG_DEFAULT_HOSTNAME fragment or select `--no-kitty-identity` for the previous identity path.
