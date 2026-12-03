Use context: `kubectl config use-context lab-main`

Enable **API audit logging** on `lab-main`.

1. Write an audit policy to `{{POLICY}}` on `lab-main-cp` with these rules, in this order:
   - `secrets` in **all** namespaces: level `Metadata` (never log the secret data)
   - `{{RES}}` in namespace `{{NS}}`: level `RequestResponse`
   - everything else: level `None`

   Do not log the stage `RequestReceived` (`omitStages`).
2. Configure `kube-apiserver` to use this policy and write the log to `{{LOG}}`, keep old log files for `{{MAXAGE}}` days
   and at most `{{MAXBACKUP}}` of them.

The API server must be healthy afterwards.
