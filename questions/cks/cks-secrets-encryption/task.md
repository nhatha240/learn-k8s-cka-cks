Use context: `kubectl config use-context lab-main`

Secrets of `lab-main` are stored **unencrypted** in etcd. Enable encryption at rest:

1. Create the file `{{ENC}}` on `lab-main-cp`: an `EncryptionConfiguration` that encrypts the resource `secrets` with the
   **`{{MODE}}`** provider, using a key named `{{KEYNAME}}` (generate a random 32-byte key). Keep `identity` as the **last**
   provider, so data written before the change can still be read.
2. Configure `kube-apiserver` to use this file (`--encryption-provider-config`). Remember that the API server runs in a pod.
3. All **existing** Secrets in namespace `{{NS}}` must be stored encrypted too, not only new ones.

Secret `{{SEC}}` in `{{NS}}` must still be readable through the API.
