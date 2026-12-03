# shellcheck shell=bash
param NSW word
derive NS "jobs-$NSW"
param PROC pick xmr-miner kdevtmpfsi kinsing-agent dbused
param BAD pick worker-a worker-b worker-c worker-d
derive OUT /opt/answers/cks-crictl-investigate/pod.txt
