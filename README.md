# k8s-exam-lab: luyện thi CKA / CKS trên cluster thật

Phòng thi giả lập theo phong cách killer.sh:
- Cluster **kubeadm thật** chạy trong VM (Multipass), không dùng kind.
- Đề chỉ làm bằng terminal, có đồng hồ đếm giờ, **chấm điểm tự động**.
- **Đề thay đổi theo seed**: tên, namespace, port, path, header và cả *kiểu lỗi* đều khác nhau mỗi lần. Học thuộc đáp án không giúp được gì.
- Chấm theo **hành vi** (curl thật, kết nối giữa pod, `kubectl auth can-i`), không so YAML, nên mọi cách làm đúng đều được điểm.

> **An toàn:** lab **không bao giờ** đọc hay ghi `~/.kube/config` của bạn. Mọi thứ nằm trong VM và trong `~/.k8s-exam-lab/`.
> Script câu hỏi tự dừng nếu context không bắt đầu bằng `lab-`, hoặc API server không phải VM của lab.

## Yêu cầu

| | |
|---|---|
| Máy | macOS (Intel hoặc Apple Silicon) hoặc Linux. **≥16 GB RAM**, ~60 GB ổ trống, ≥8 luồng CPU nên có |
| Công cụ | `multipass`, `jq`, `make`, `git` (kubectl/helm trên máy **không bắt buộc**) |
| Mạng | Lần dựng đầu cần internet để tải image Ubuntu, gói Kubernetes và container image |

```bash
# macOS
brew install --cask multipass      # cần mật khẩu sudo
brew install jq
# Linux
sudo snap install multipass && sudo apt install -y jq make
```

## Cài đặt

```bash
git clone git@github.com:nhatha240/learn-k8s-cka-cks.git && cd learn-k8s-cka-cks
make install          # tạo symlink ~/.local/bin/lab (không cần sudo), sau đó chạy lab doctor
lab doctor            # kiểm tra máy
lab up                # dựng cluster lần đầu: 30–45 phút, rồi tự chụp snapshot "clean"
```

| Cluster | Node | Phiên bản | CNI | Dùng cho |
|---|---|---|---|---|
| `lab-main` | lab-main-cp + 2 worker | v1.37 (bản đang dùng trong kỳ thi) | Cilium (Ingress + Gateway API) | gần như mọi câu |
| `lab-upgrade` | lab-upg-cp + 1 worker | v1.36 | Calico | upgrade, etcd restore, CNI, API server hỏng |

Máy dưới 24 GB RAM thì `lab-upgrade` chỉ được bật khi câu hỏi cần đến nó.

## Luyện tập

```bash
lab list                         # danh sách câu hỏi
lab practice cka-netpol-blocked  # dựng 1 câu (seed ngẫu nhiên). Thêm --seed N để lặp lại đúng đề đó
lab ssh lab-main-cp              # vào "máy thi" (có kubectl, helm, etcdctl, crictl, ssh tới mọi node)
lab grade                        # chấm điểm
lab solution 1                   # xem lời giải (chỉ mở sau khi đã chấm)
lab end                          # dọn dẹp
lab restore                      # cluster hỏng nặng: đưa về snapshot sạch (~5 phút)
```

Chế độ thi đầy đủ (`lab exam cka`: 16–17 câu, 2 giờ, đạt từ 66%), thống kê và web UI đang được phát triển.

## Kiểm tra ngân hàng câu hỏi (selftest)

Mỗi câu phải qua đủ chu trình: `setup` → `check` **phải trượt**; `solution` → `check` **phải đạt**; `cleanup` → không để lại gì.
Selftest tự chọn seed sao cho **mọi biến thể lỗi** của câu đều được chạy.

```bash
make selftest                     # toàn bộ (vài giờ), hoặc:
lab selftest cka-etcd-restore     # một vài câu
```
Kết quả nằm ở `~/.k8s-exam-lab/selftest/<thời-gian>/results.tsv`, kèm log từng bước.
`INFRA` nghĩa là API server không khỏe trong lúc chạy (máy thiếu CPU), không phải câu hỏi sai. Hãy chạy lại câu đó.

**Mẹo hiệu năng:** đóng các ứng dụng nặng (Activity Monitor, IDE, trình duyệt nhiều tab) trong lúc chạy lab. Control plane trong VM rất nhạy với việc thiếu CPU.

## Thêm câu hỏi mới

Mỗi câu nằm trong `questions/<cka|cks>/<id>/`:

| File | Nội dung |
|---|---|
| `meta.yaml` | `id, exam, domain, weight, difficulty (1-3), context, requires, time_estimate`; tùy chọn `restore: lab-upgrade` (câu không hoàn tác được), `exclusive: <nhóm>` (không chung đề với câu cùng nhóm) |
| `params.sh` | biến thể theo seed: `param NS pick a b c`, `param PORT int 30000 30999`, `param X word`, `param X hex 6`, `param X sample 2 a b c`, `derive NAME "giá trị"` |
| `task.md` | đề tiếng Anh, giống đề thi thật; dùng `{{VAR}}`, và các khối `<!-- FAULT=x -->…<!-- /FAULT -->` chỉ hiện với biến thể tương ứng |
| `setup.sh` | idempotent, tạo tình huống (kể cả làm hỏng); namespace tạo bằng `lab_ns` |
| `check.sh` | `check "mô tả" <lệnh>` … `finish`. In `SCORE x/y`, exit 0 khi đạt hết |
| `solution.md` | các bước giải + **giải thích tiếng Việt** |
| `solution.sh` | lời giải tự động (chỉ selftest dùng) |
| `cleanup.sh` | trả cluster về trạng thái cũ |

Quy tắc:
1. Mọi script bắt đầu bằng `. /opt/lab/lib/question.sh`, và dùng `k`/`h` (đã gắn sẵn `--context`), **không** gọi `kubectl` trần.
2. Chấm hành vi, không so YAML.
3. Lỗi ở mức node phải backup vào `/root/lab-backup/<id>/` và cleanup phải khôi phục lại.
4. Không hardcode phiên bản: dùng `versions.env` (`IMG_*`, `K8S_*`).
5. `make lint` phải sạch. **Câu chưa qua `lab selftest` thì chưa được đưa vào đề.**

Xem `CLAUDE.md` để biết kiến trúc chi tiết và các lỗi đã gặp.
