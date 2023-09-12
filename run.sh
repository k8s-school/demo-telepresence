telepresence connect

git clone https://github.com/datawire/edgey-corp-go.git
cd edgey-corp-go
git checkout 769fc34fba
kubectl apply -f edgey-corp-go/k8s-config/edgey-corp-web-app-no-mapping.yaml

http://verylargejavaservice.default:8080/
