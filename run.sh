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

curl http://verylargejavaservice.default:8080/

# Run application locally
cd "$APP_DIR"/DataProcessingService
go install github.com/pilu/fresh@master
fresh &
sleep 5
curl localhost:3000/color

# Route traffic from the cluster to your local application
telepresence intercept dataprocessingservice --port 3000

COLOR="purple"
sed -i 's/var color string = "green"/var color string = "$COLOR"/' "$APP_DIR"/DataProcessingService/main.go
curl -s localhost:3000/color  | grep "$COLOR"
