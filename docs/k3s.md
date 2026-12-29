[Main](../README.md)

## [05] k3s

### [05-01] Get cluster info

```bash
sudo k3s kubectl get nodes -o wide
```

```bash
sudo k3s kubectl get pods -A -o wide
```

```bash
sudo k3s kubectl get nodes -o wide && sudo k3s kubectl get pods -A -o wide
```

### [05-02] Get all node lables

```bash
sudo k3s kubectl get node oscar-delta-alpha \
    -o json \
    | jq '.metadata.labels'
```

### [05-03] Create secret

```bash
sudo k3s kubectl -n kube-system create secret generic "$SECRET_NAME" \
  --from-literal=token='SECRET_CONTENT'
```

```bash
sudo k3s kubectl -n kube-system create secret generic cloudflare-api \
  --from-literal=token='CLOUDFLARE_API_TOKEN'
```

### [05-04] Check secret info

```bash
sudo k3s kubectl -n kube-system get secret "$SECRET_NAME"
```

### [05-05] Check secret without output

```bash
sudo k3s kubectl -n kube-system get secret "$SECRET_NAME" \
  -o jsonpath='{.data.token}' | wc -c
```

### [05-06] Get all nodes labels

```bash
sudo k3s kubectl get nodes -o json \
  | jq '.items[] | {
      node: .metadata.name,
      labels: .metadata.labels
    }'
```

[Main](../README.md)
