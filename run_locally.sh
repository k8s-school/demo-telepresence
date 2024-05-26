#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

APP_DIR="$DIR/edgey-corp-go"

echo "Access remote service locally"
curl  --silent  --fail http://dataprocessingservice.default:3000/color

# Run application locally
cd "$APP_DIR"/DataProcessingService
go install github.com/pilu/fresh@master
# Build and run the application
fresh &
sleep 5
curl localhost:3000/color

# Route traffic from the cluster to your local application
telepresence intercept dataprocessingservice --port 3000

echo "Edit source code locally"
COLOR="purple"
sed -i "s/var color string = \"green\"/var color string = \"$COLOR\"/" "$APP_DIR"/DataProcessingService/main.go

echo "Wait for service to be rebuild and relaunched"
sleep 20

echo "Wait for service to be reachable"
attempt_counter=0
max_attempts=6
until $(curl --output /dev/null --silent --head --fail http://localhost:3000/color); do
    if [ ${attempt_counter} -eq ${max_attempts} ];then
      echo "Max attempts reached"
      exit 1
    fi

    printf '.'
    attempt_counter=$(($attempt_counter+1))
    sleep 10
done

echo "Access local service"
curl -s localhost:3000/color  | grep "$COLOR"

echo "Access local service through k8s"
curl  --silent  --fail http://dataprocessingservice.default:3000/color
