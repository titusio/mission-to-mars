# Deploy test

```bash
godot --headless --export-release "Web" export/index.html
docker compose -f ./deploy/compose.yaml up -d
```

Now up on `http://localhost:8080`
