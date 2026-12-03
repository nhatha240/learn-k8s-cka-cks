# Solution

```bash
kubectl -n {{NS}} get pod {{POD}} -o jsonpath='{.status.containerStatuses[0].containerID}'   # containerd://<id>
ssh {{NODE}}
sudo -i
crictl inspect --output go-template --template '{{.info.pid}}' <id>    # PID of the container's main process on the node
strace -f -e trace=openat -p <pid>
# [pid 12345] openat(AT_FDCWD, "{{TARGET}}", O_RDONLY) = -1 ENOENT (No such file or directory)
exit; exit
echo {{TARGET}} > {{OUT}}
```

**Giải thích:**
- Tiến trình trong container cũng là tiến trình bình thường của node, chỉ ở trong namespace riêng. Có PID trên node là `strace` được.
- `-f` theo cả tiến trình con: ở đây `sh` gọi `cat`, và chính `cat` mới mở file.
- `-e trace=openat` (hoặc `-e trace=file`) lọc bớt nhiễu. Trên arm64 không có syscall `open`, chỉ có `openat`.
