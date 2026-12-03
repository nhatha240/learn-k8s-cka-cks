# shellcheck shell=bash
param NSW word
derive NS "logs-$NSW"
param APP pick payments ledger tracker inventory
param SIDE pick log-shipper log-tail streamer forwarder
param LOGDIR pick /var/log/app /opt/app/logs /srv/logs
param LOGFILE pick app.log events.log access.log
param MARK hex 8
