## Common

### Host SSH key

```bash
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

### Connect to Dev Container from external terminal

```bash
docker ps --filter "label=devcontainer.local_folder" --format 'table {{.ID}}\t{{.Names}}\t{{.RunningFor}}'
```

```bash
docker exec -it -u vscode <container_id> zsh
```
