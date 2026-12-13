# Kitty identity and ABI compatibility

Kitty uses `NAME=Kitty`, `PRETTY_NAME=Kitty` and `ID=kitty` in os-release. The workspace ships a staged `/usr/lib/os-release`, a relative `/etc/os-release` symlink, and a console issue message. Identity-enabled packages include the overlay. Kitty profiles enable it by default after the interface test. The explicit upstream benchmark and the historical suffix option are separate comparisons. The downstream source patch optionally changes the early boot announcement to `Kitty kernel 7.3.8`. Kbuild uses the upstream numerical version with `CONFIG_LOCALVERSION=""`, automatic local versioning disabled, and explicit empty `LOCALVERSION`. The Kitty revision and variant hash remain in artifact metadata. Neither name nor revision is appended to the numeric kernel release.

## System-name compatibility

Keep the UTS system name `Linux` as a compatibility identifier. Consequently `uname -s`, `os.uname().sysname` and kernel protocol-facing interfaces retain that value. The normal identity for applications and desktop distribution display is os-release. Keep the kernel's existing attribution, license text, API names, compiler targets and /proc/version format. The configure switch and branding patch are independently reviewable.

| Consumer | Evidence and consequence |
| --- | --- |
| Steam, Proton and Wine | The container runtime uses Linux namespaces and Proton uses Wine, which has Linux-specific build targets. Outside a compatibility test, targeting a new UTS name puts runtime branches, launch checks or native build logic at risk. Steam/Proton/Wine applications are not part of the boot smoke test. [Valve runtime](https://github.com/ValveSoftware/steam-runtime) · [Wine requirements](https://github.com/wine-mirror/wine/blob/master/README.md) |
| Python | CPython exposes the uname system via platform.system() and distro metadata separately via platform.freedesktop_os_release(). On the host it reported Linux for the former. A renamed UTS value would affect packages branching on platform.system(). [CPython platform.py](https://github.com/python/cpython/blob/main/Lib/platform.py) |
| Rust | rustc reported `target_os="linux"`. Keep that target and its Cargo conditionals. The target is selected by the toolchain, so this is not evidence that a UTS rename would directly retarget all Rust executables. [Rust target configuration](https://doc.rust-lang.org/reference/conditional-compilation.html) |
| GNU GCC and LLVM | Both installed compilers reported `x86_64-pc-linux-gnu`. The installed GNU config.guess recognized the ordinary uname values. With a temporary PATH shim that changed only uname -s and -r to Kitty and 7.3.8, it failed to classify the host. This demonstrates a build-system regression without changing the running kernel. [LLVM host-triple handling](https://github.com/llvm/llvm-project/blob/main/llvm/cmake/config-ix.cmake) |
| Portage | The checked-out Portage implementation selects Linux-specific code in process setup, emerge actions and merges with platform.system() and uses uname for settings. Changing UTS would bypass branches. |
| Flatpak | The host binary started for a version probe. The sandbox depends on Linux namespace interfaces and runtime policy. A renamed kernel was not tested with an application. [Flatpak namespace requirements](https://github.com/flatpak/flatpak/wiki/User-namespace-requirements) |

## Package collision and rollout

A bare kernel release is also the /lib/modules directory name. Distinct kernels with the same numerical release must use separate target roots unless the package manager atomically selects matching image, initramfs and modules. The workspace retains variants in separate package directories. No kernel is installed to the host. Roll back by booting the previously staged matching image and module tree in a disposable target. Old suffix-bearing builds remain available for comparison while compatibility tests run.

The QEMU identity test runs the direct uname syscall interface via libc, checks the numerical release and actual Kitty os-release contents in guest userspace, and requires the branded boot line in the captured serial stream. This is an interface test. It cannot substitute for launching a game, Wine app, Flatpak or ebuild inside a full Kitty userspace.
