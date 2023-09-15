#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

telepresence connect

APP_DIR="$DIR/edgey-corp-go"

# Install application on k8s
if [ ! -d "$APP_DIR" ]; then
    git clone https://github.com/datawire/edgey-corp-go.git "$APP_DIR"
fi
cd "$APP_DIR"
git checkout 769fc34fba
kubectl apply -f "$APP_DIR"/k8s-config/edgey-corp-web-app-no-mapping.yaml
kubectl wait --for=condition=available --timeout=600s deployment/verylargejavaservice

curl -s http://verylargejavaservice.default:8080/
curl -s http://verylargejavaservice.default:8080/ | grep "Welcome to the EdgyCorp WebApp"