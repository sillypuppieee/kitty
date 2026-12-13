# Next kernel development steps

1. Run the ebuild inside a disposable Gentoo guest. Test native GPKG creation, upgrades, and previous-kernel retention.
2. Compile the generic and laptop profiles and exercise firmware, suspend and graphics on physical hardware through an explicitly approved isolated boot.
3. Review release key provisioning, signature verification policy, remote binary transport and rollback before operating a public repository.
4. Run comparable upstream baseline benchmarks and add isolated KUnit and Linux selftests suited to the selected profiles.
5. Test kernel.org updates over a working network. Validate each new candidate before changing the pin.
