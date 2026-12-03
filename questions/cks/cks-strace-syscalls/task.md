Use context: `kubectl config use-context lab-main`

Pod `{{POD}}` in namespace `{{NS}}` runs on `{{NODE}}`. Every few seconds its main process tries to **open a file**
that does not exist in the container. Its command line is obfuscated.

Use `strace` on `{{NODE}}` to watch the process' system calls. Write the **absolute path** of the file it tries to open into
`{{OUT}}` on `lab-main-cp`.
