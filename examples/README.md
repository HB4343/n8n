# Tool Integration Examples

Diese Beispiele zeigen, wie du deine lokalen Tools mit n8n in der Cloud integrierst.

## 📁 Struktur

```
examples/
├── tool-api-server.js          # HTTP API für Tool-Ausführung
├── tools/                      # Beispiel-Tools
│   ├── build.sh               # Build-Tool
│   ├── test.sh                # Test-Tool
│   └── deploy.sh              # Deploy-Tool
└── workflows/                  # n8n Workflow-Templates
    └── software-lifecycle.json # Kompletter Build→Test→Deploy Flow
```

## 🚀 Quick Start

### 1. Tool API Server lokal testen

```bash
cd examples

# Dependencies installieren
npm init -y
npm install express

# Server starten
TOOL_API_KEY=test-key-123 node tool-api-server.js

# In neuem Terminal: API testen
curl -X POST http://localhost:3000/tools/execute \
  -H "Authorization: Bearer test-key-123" \
  -H "Content-Type: application/json" \
  -d '{"tool": "build", "args": ["production"]}'
```

### 2. Tool API auf Railway deployen

**Erstelle `Dockerfile` für Tool API:**
```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY tool-api-server.js .
COPY tools/ ./tools/

RUN npm init -y && npm install express

EXPOSE 3000

CMD ["node", "tool-api-server.js"]
```

**Deploy:**
```bash
# Im examples/ Verzeichnis
railway init --name my-tool-api
railway variables set TOOL_API_KEY=$(openssl rand -hex 32)
railway variables set ALLOWED_TOOLS=build,test,deploy
railway up
```

### 3. Workflow in n8n importieren

1. n8n öffnen (Codespace oder Railway)
2. Workflows → Import from File
3. `workflows/software-lifecycle.json` auswählen
4. Environment Variable setzen:
   - `TOOL_API_URL`: `https://<tool-api>.railway.app`
5. Credential erstellen:
   - Name: "Tool API Auth"
   - Type: "Header Auth"
   - Name: `Authorization`
   - Value: `Bearer <TOOL_API_KEY>`

### 4. Workflow testen

```bash
# Webhook URL aus n8n kopieren
WEBHOOK_URL="https://<n8n>.railway.app/webhook/trigger-build"

# Build triggern
curl -X POST $WEBHOOK_URL \
  -H "Content-Type: application/json" \
  -d '{"environment": "staging", "version": "1.0.0"}'
```

## 🔧 Eigene Tools hinzufügen

### Shell-Script Tool

```bash
# tools/my-tool.sh erstellen
cat > tools/my-tool.sh << 'EOF'
#!/bin/bash
set -e

echo "🔧 Running my-tool..."
ARG1=${1:-default}

# Deine Logik hier
# ...

echo "✅ Done!"
EOF

chmod +x tools/my-tool.sh
```

### Tool API Server erweitern

```javascript
// In tool-api-server.js
const allowedTools = ['build', 'test', 'deploy', 'my-tool'];
```

### n8n Workflow anpassen

```json
{
  "parameters": {
    "method": "POST",
    "url": "={{ $env.TOOL_API_URL }}/tools/execute",
    "sendBody": true,
    "bodyParameters": {
      "parameters": [
        {
          "name": "tool",
          "value": "my-tool"
        },
        {
          "name": "args",
          "value": "={{ [$json.customArg] }}"
        }
      ]
    }
  }
}
```

## 🛡️ Security Best Practices

### 1. API Key Management
```bash
# Generiere starke Keys
openssl rand -hex 32

# In Railway/n8n als Environment Variable
railway variables set TOOL_API_KEY=<generated-key>

# In n8n Credentials, nicht hardcoded in Workflows
```

### 2. Tool Whitelisting
```javascript
// Nur explizit erlaubte Tools
const allowedTools = process.env.ALLOWED_TOOLS?.split(',') || [];
```

### 3. Input Validation
```bash
# In tools/*.sh
if [[ ! "$1" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "Invalid input"
  exit 1
fi
```

### 4. Timeout & Resource Limits
```javascript
const execOptions = {
  timeout: 300000, // 5 min max
  maxBuffer: 10 * 1024 * 1024, // 10MB output
};
```

## 🎓 Workflow-Templates

### Einfacher Build
```json
{
  "nodes": [
    {"type": "webhook", "name": "Trigger"},
    {"type": "httpRequest", "name": "Build Tool"},
    {"type": "respondToWebhook", "name": "Response"}
  ]
}
```

### Build → Test → Deploy (siehe `software-lifecycle.json`)
- ✅ Error Handling
- ✅ Conditional Branching
- ✅ Environment Variables
- ✅ Response Formatting

### Scheduled Maintenance
```json
{
  "nodes": [
    {"type": "schedule", "name": "Daily 2 AM"},
    {"type": "httpRequest", "name": "Backup Tool"},
    {"type": "httpRequest", "name": "Cleanup Tool"},
    {"type": "slack", "name": "Notify Team"}
  ]
}
```

## 🔄 Integration mit GitHub Actions

### Workflow triggern aus GitHub

```yaml
# .github/workflows/deploy.yml
name: Deploy via n8n

on:
  push:
    branches: [main]

jobs:
  trigger-n8n:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Trigger n8n Workflow
        run: |
          curl -X POST ${{ secrets.N8N_WEBHOOK_URL }} \
            -H "Content-Type: application/json" \
            -d "{\"environment\": \"production\", \"version\": \"${{ github.sha }}\"}"
```

## 📊 Monitoring

### Tool API Logs
```bash
# Railway
railway logs --service tool-api

# Lokal
pm2 start tool-api-server.js --name tool-api
pm2 logs tool-api
```

### n8n Execution Logs
```bash
# In n8n UI: Executions → Filter by Workflow
# Via API:
curl https://<n8n>.railway.app/api/v1/executions \
  -H "X-N8N-API-KEY: $N8N_API_KEY"
```

## 🚨 Troubleshooting

### Tool nicht gefunden
```bash
# Prüfe Pfad und Permissions
ls -la examples/tools/
chmod +x examples/tools/*.sh
```

### API Timeout
```javascript
// In tool-api-server.js timeout erhöhen
const execOptions = {
  timeout: 600000, // 10 Minuten
};
```

### Railway Deployment Fehler
```bash
# Logs prüfen
railway logs

# Redeploy
railway up --detach
```

## 📚 Weiterführende Infos

- [n8n HTTP Request Node Docs](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.httprequest/)
- [n8n Webhook Docs](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.webhook/)
- [Railway Deployment Guide](https://docs.railway.app/deploy/deployments)
- [Express.js Security Best Practices](https://expressjs.com/en/advanced/best-practice-security.html)
