#!/bin/bash

set -euxo pipefail

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

telepresence connect
curl -ik https://kubernetes.default
APP_DIR="$DIR/edgey-corp-go"

# Install application on k8s
if [ ! -d "$APP_DIR" ]; then
    git clone https://github.com/datawire/edgey-corp-go.git "$APP_DIR"
fi
cd "$APP_DIR"
git checkout 769fc34fba
kubectl apply -f "$APP_DIR"/k8s-config/edgey-corp-web-app-no-mapping.yaml
kubectl wait --for=condition=available --timeout=600s deployment/verylargejavaservice

echo "List services after telepresence connect"
telepresence list

echo "Wait for service to be reachable"
attempt_counter=0
max_attempts=6
until $(curl --output /dev/null --silent --head --fail http://verylargejavaservice.default:8080); do
    if [ ${attempt_counter} -eq ${max_attempts} ];then
      echo "Max attempts reached"
      exit 1
    fi

    printf '.'
    attempt_counter=$(($attempt_counter+1))
    sleep 10
done

echo "Access locally to remote service"
curl  --silent  --fail http://verylargejavaservice.default:8080
