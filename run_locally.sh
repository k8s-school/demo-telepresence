#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

APP_DIR="$DIR/edgey-corp-go"

# Run application locally
cd "$APP_DIR"/DataProcessingService
go install github.com/pilu/fresh@master
# Build and run the application
fresh &
sleep 5
curl localhost:3000/color

# Route traffic from the cluster to your local application
telepresence intercept dataprocessingservice --port 3000

COLOR="purple"
sed -i 's/var color string = "green"/var color string = "$COLOR"/' "$APP_DIR"/DataProcessingService/main.go
curl -s localhost:3000/color  | grep "$COLOR"
