# Verification keys

gregkh.gpg contains Greg Kroah-Hartman's primary OpenPGP certificate and its self-certified stable release identity. Its full primary fingerprint is 647F28654894E3BD457199BE38DBBDC86092693E. The public packets came from the GitHub profile key export and were matched against the independent kernel.org fingerprint. For future releases, review the complete, refreshed upstream key and its revocation status. [kernel.org signatures](https://www.kernel.org/signature.html) · [Greg's public key export](https://github.com/gregkh.gpg)

The local package cache can use a separate, operator-installed Ed25519 public verification key named local-package.pem. Keep production signing keys outside the project. The cache verification test generates an ephemeral key in its untracked staging directory and removes it after the test.
