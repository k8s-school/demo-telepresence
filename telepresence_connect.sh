#!/bin/bash

set -euxo pipefail

# Install the traffic-manager in the cluster (namespace 'ambassador'), once per cluster
if ! kubectl get deployment traffic-manager -n ambassador > /dev/null 2>&1; then
    telepresence helm install
fi

# Start the daemons: the root daemon needs sudo to configure the network and DNS of the workstation
telepresence connect
telepresence status

# The cluster DNS and network are reachable from the workstation
curl -ik https://kubernetes.default
