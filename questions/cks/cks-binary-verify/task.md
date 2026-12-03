Use context: `kubectl config use-context lab-main`

Directory `{{DIR}}` on `lab-main-cp` holds the binaries `kubeadm`, `kubectl` and `kubelet` that someone downloaded for an upgrade.
File `{{DIR}}/release.sha512` lists the official SHA-512 checksums of these three binaries.

Verify every binary. **Delete** each binary whose checksum does **not** match, and leave the matching ones (and `release.sha512`) untouched.
