# telepresence-demo

Demo of [Telepresence](https://telepresence.io) 2.32: reach the services of a Kubernetes cluster from the workstation, then intercept the traffic of a service and send it to a version running locally.

Based on the [Telepresence quick start](https://telepresence.io/docs/quick-start) and the [edgey-corp-go](https://github.com/datawire/edgey-corp-go) sample application.

```bash
# Telepresence client, in /usr/local/bin
./install_telepresence.sh
# Traffic-manager in the cluster, then connect the workstation (sudo password for the root daemon)
./telepresence_connect.sh
# Sample application: verylargejavaservice -> dataprocessingservice -> verylargedatastore
./install_on_k8s.sh
# Run dataprocessingservice locally, intercept it, change its color
./run_locally.sh
```

Open http://verylargejavaservice.default:8080 in a browser on the workstation: the page color comes from `dataprocessingservice`, green in the cluster, purple once intercepted.

Clean up:

```bash
telepresence quit -s
kubectl delete -f edgey-corp-go/k8s-config/edgey-corp-web-app-no-mapping.yaml
telepresence helm uninstall
```
