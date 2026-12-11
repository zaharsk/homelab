[Main](../README.md)

## 04 Docker

### 04-01 Lint compose.yaml

```sh
docker run -t --rm -v ${PWD}:/app zavoloklom/dclint . --fix
```

### 04-02 Check security

```sh
docker run -t -v "${PWD}":/path checkmarx/kics scan -p /path -o "/path/"
```

[Main](../README.md)
