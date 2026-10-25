#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

APP_DIR="$DIR/edgey-corp-go"
BIN="/tmp/dataprocessingservice"
COLOR="purple"

wait_for_local_service() {
    attempt_counter=0
    max_attempts=12
    until curl --output /dev/null --silent --fail http://localhost:3000/color; do
        if [ ${attempt_counter} -eq ${max_attempts} ];then
          echo "Max attempts reached"
          exit 1
        fi
        printf '.'
        attempt_counter=$(($attempt_counter+1))
        sleep 5
    done
}

echo "Access remote service locally"
curl --silent --fail http://dataprocessingservice.default:3000/color

echo "Build and run the application locally"
cd "$APP_DIR"/DataProcessingService
go build -o "$BIN" .
"$BIN" &
PID=$!
wait_for_local_service
curl --silent --fail localhost:3000/color

echo "Route traffic from the cluster to your local application"
telepresence intercept dataprocessingservice --port 3000
telepresence list

echo "Edit source code locally, then rebuild and restart the application"
sed -i "s/var color string = \"green\"/var color string = \"$COLOR\"/" main.go
kill $PID
go build -o "$BIN" .
"$BIN" &
PID=$!
wait_for_local_service

echo "Access local service"
curl --silent --fail localhost:3000/color | grep "$COLOR"

echo "Access local service through k8s"
curl --silent --fail http://dataprocessingservice.default:3000/color | grep "$COLOR"
curl --silent --fail http://verylargejavaservice.default:8080 | grep -i "$COLOR"

echo "Stop the intercept: the cluster serves its own version again"
telepresence detach dataprocessingservice
kill $PID
git checkout main.go
