[Main](../README.md)

## [06] Argo CD

### [06-01] Create OIDC client_secret secret

```bash
kubectl create secret generic argocd-secret \
  -n argocd \
  --from-literal=oidc.argocd.clientSecret="$ARGOCD_OIDC_CLIENT_SECRET"
```

[Main](../README.md)
