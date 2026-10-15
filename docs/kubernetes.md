# Kubernetes (k3s)

A small k3s cluster: one control-plane VM and one worker VM.

## What is in the repository
```
kubernetes/
  nginx-deployment.yml    demo: 3 replicas of nginx
  nginx-service.yml       NodePort service for the demo
  vaultwarden.yml         namespace-scoped PVC, Deployment and NodePort Service
```

## Demo: nginx
- `nginx-deployment.yml`: a Deployment named `nginx` with **3 replicas**, image `nginx:latest`. Kubernetes keeps
  3 pods running, and replaces any that die.
- `nginx-service.yml`: a Service of type **NodePort**. It selects pods with the label `app: nginx` and exposes
  them on port **30080** on every node. A NodePort is the simplest way to reach a pod from the LAN.

Apply and check:
```
kubectl apply -f kubernetes/nginx-deployment.yml -f kubernetes/nginx-service.yml
kubectl get pods -o wide
kubectl get svc nginx-service
curl http://<node-ip>:30080
```

## Vaultwarden
```mermaid
flowchart LR
    U["Browser<br/>(HTTPS needed, see notes)"] -->|"NodePort 30400"| S["Service: vaultwarden"]
    S --> D["Deployment: vaultwarden<br/>1 replica"]
    D --> P[("PersistentVolumeClaim<br/>1 Gi, mounted at /data")]
    SEC["Secret: vaultwarden-secret<br/>(created by hand, not in Git)"] -.->|"ADMIN_TOKEN"| D
```
- Everything lives in the namespace `vaultwarden`.
- **PVC** `vaultwarden-pvc` asks for 1 Gi (`ReadWriteOnce`). k3s fulfills it with its built-in local-path storage,
  so the data lives on the node's disk.
- **Deployment** runs one replica of `vaultwarden/server:latest`, listening on container port 80, with the PVC
  mounted at `/data`.
- **ADMIN_TOKEN** is read from a Kubernetes **Secret** called `vaultwarden-secret` (key `ADMIN_TOKEN`).
  The secret is deliberately **not** in this repository.
- **Service** type NodePort exposes it on port **30400**.

### Create it
```
kubectl create namespace vaultwarden
kubectl create secret generic vaultwarden-secret -n vaultwarden --from-literal=ADMIN_TOKEN='<value from your password manager>'
kubectl apply -f kubernetes/vaultwarden.yml
kubectl get pods -n vaultwarden
```
Order matters: the namespace and the secret must exist before the Deployment starts, otherwise the pod stays in
`CreateContainerConfigError`.

### Notes and risks
- **HTTPS is required for the web vault.** Browsers only allow the crypto features Vaultwarden needs on HTTPS
  (or localhost). Put it behind Nginx Proxy Manager with a certificate, or use an Ingress with TLS.
- The data is on one node's local disk. **Back up the PVC data**, or the passwords are lost with the node.
- A weak or leaked `ADMIN_TOKEN` gives control of the admin page. Use a long random value, and prefer the hashed
  (Argon2) token format from the Vaultwarden documentation.
- `latest` tag: pin a version.

## Reference: build the cluster (not recorded from the original build)
Control plane:
```
curl -sfL https://get.k3s.io | sh -
sudo cat /var/lib/rancher/k3s/server/node-token     # needed by the worker; treat as a secret
```
Worker (replace the placeholders):
```
curl -sfL https://get.k3s.io | K3S_URL=https://<master-ip>:6443 K3S_TOKEN='<node-token>' sh -
```
Check from the master:
```
sudo k3s kubectl get nodes
```
Both nodes should be `Ready`.

## To document when the server is back
These were part of the lab but their files and settings are not in this repository:
- ArgoCD installation and the Application definitions (GitOps).
- Gitea running on Kubernetes (NodePort 30300).
- Helm usage and any Ingress (k3s ships Traefik by default).
- The `vaultwarden` namespace creation and backup.
- The `webapp` test deployment.
