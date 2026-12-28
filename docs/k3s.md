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

[Main](../README.md)
