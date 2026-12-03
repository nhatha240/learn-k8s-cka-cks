Use context: `kubectl config use-context lab-main`

Run `sudo kube-bench run --targets master` on `lab-main-cp`. Fix the findings for **kube-scheduler** and **kube-controller-manager**:

- profiling must be **disabled** on both (`--profiling=false`)
- both must listen on the **loopback address only** (`--bind-address=127.0.0.1`), so their ports `10259` and `10257` are not reachable from other nodes

Both components must be running and healthy when you are done. Do not change any other flag.
