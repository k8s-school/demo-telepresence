#!/bin/bash

echo "Example debugging using ephemeral containers"

kubectl run ephemeral-demo --image=registry.k8s.io/pause:3.1 --restart=Never
kubectl exec -it ephemeral-demo -- sh
kubectl debug -it ephemeral-demo --image=busybox:1.28 --target=ephemeral-demo
kubectl describe pod ephemeral-demo
kubectl delete pod ephemeral-demo

echo "Debugging using a copy of the Pod "
