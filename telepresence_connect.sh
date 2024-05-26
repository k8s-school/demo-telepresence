#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

telepresence connect
telepresence list

# Check access to k8s dns/network
curl -ik https://kubernetes.default
