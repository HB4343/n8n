# n8n Cloud Lifecycle Setup

**Ziel:** Vollständig Cloud-basierte Entwicklung (GitHub Codespaces) + Runtime (n8n Cloud oder Self-Hosted) für Software-Entwicklung und -Wartung mit eigenen Tools.

---

## 🎯 Übersicht: Zwei parallele Pfade

### 1️⃣ **Entwicklung**: GitHub Codespaces (mit AI-Assistent)
- **Wo:** Direkt in diesem Repo via Codespaces
- **Was:** Code ändern, testen, debuggen, Tools integrieren
- **Vorteil:** Überall verfügbar, konsistente Umgebung, volle Dev-Power
- **Kosten:** GitHub Free (60h/Monat), Pro (90h/Monat)

### 2️⃣ **Runtime**: n8n Cloud-Instanz (24/7)
- **Option A: n8n.cloud** (Managed)
  - Schnellstart, automatische Updates, Support
  - Custom Nodes möglich, aber kein Shell/Execute Command
  - ~$20-50/Monat je nach Plan

- **Option B: Self-Hosted Cloud** (Railway, Render, Fly.io, AWS)
  - Volle Kontrolle, alle Nodes inkl. Execute Command
  - Custom Tools direkt integrierbar
  - ~$5-25/Monat für kleine Instanzen

---

## 🚀 Quick Start: In 30 Minuten live

### Schritt 1: Codespace starten (Development)

```bash
# Im GitHub Repo: Code → Codespaces → Create codespace on master
# Oder via CLI:
gh codespace create --repo n8n-io/n8n

# Nach Start (automatisch via postCreateCommand):
# - pnpm install läuft
# - pnpm build läuft
# → Fertig in ~5-10 Minuten
```

**Codespace-Features:**
- ✅ PostgreSQL läuft automatisch (docker-compose)
- ✅ Ports 5678 (n8n UI) und 8080 forwarded
- ✅ Deine lokalen SSH-Keys gemountet für Git
- ✅ `.n8n` Daten persistent (solange Codespace existiert)

**n8n starten:**
```bash
pnpm start
# Öffnet automatisch: https://<codespace-name>-5678.app.github.dev
```

---

### Schritt 2: Runtime deployen (Production)

#### **Option A: n8n Cloud (empfohlen für Start)**

1. Gehe zu [n8n.cloud/register](https://app.n8n.cloud/register)
2. Erstelle Trial-Instanz (14 Tage kostenlos)
3. URL: `https://<dein-name>.app.n8n.cloud`
4. Workflows exportieren aus Codespace → Importieren in Cloud

**Custom Tools integrieren:**
- ✅ HTTP Request Node (Tool als HTTP API)
- ✅ Webhook (Tool ruft n8n)
- ✅ Custom Nodes (via npm-Paket)
- ❌ Execute Command (nicht verfügbar)

---

#### **Option B: Self-Hosted auf Railway** (volle Kontrolle)

**Warum Railway:**
- $5 Gratis-Credit/Monat (Hobby Plan)
- Automatisches HTTPS
- PostgreSQL inklusive
- Einfaches Deployment via GitHub

**Deploy-Schritte:**

1. **Railway-Projekt erstellen:**
```bash
# Install Railway CLI
npm install -g @railway/cli

# Login
railway login

# Neues Projekt
railway init
```

2. **PostgreSQL hinzufügen:**
```bash
railway add postgresql
```

3. **Environment Variables setzen:**
```bash
railway variables set N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)
railway variables set N8N_BASIC_AUTH_ACTIVE=true
railway variables set N8N_BASIC_AUTH_USER=admin
railway variables set N8N_BASIC_AUTH_PASSWORD=<dein-sicheres-passwort>
railway variables set WEBHOOK_URL=https://<dein-projekt>.up.railway.app
railway variables set N8N_HOST=<dein-projekt>.up.railway.app
railway variables set N8N_PROTOCOL=https
railway variables set NODE_ENV=production

# PostgreSQL (automatisch von Railway gesetzt)
# DB_TYPE, DB_POSTGRESDB_HOST, etc.
```

4. **Build & Deploy:**
```bash
# Im Repo-Root
pnpm build

# Railway Dockerfile verwenden
railway up
```

**`railway.toml` (erstellen):**
```toml
[build]
builder = "DOCKERFILE"
dockerfilePath = "docker/images/n8n/Dockerfile"

[deploy]
startCommand = "n8n start"
restartPolicyType = "ON_FAILURE"
restartPolicyMaxRetries = 10
```

**Alternativ: `Dockerfile` für Railway** (einfacher):
```dockerfile
FROM n8nio/n8n:latest

# Custom Tools hinzufügen
COPY ./my-tools /home/node/my-tools
RUN chmod +x /home/node/my-tools/*.sh

# Environment
ENV N8N_CUSTOM_EXTENSIONS=/home/node/custom-nodes

EXPOSE 5678
```

---

### Schritt 3: Tools integrieren

#### **Lokale Tools verfügbar machen**

**A) Tool als HTTP API (empfohlen):**

```javascript
// In Codespace: my-tool-api.js
const express = require('express');
const { exec } = require('child_process');

const app = express();
app.use(express.json());

app.post('/tool/execute', (req, res) => {
  const { command, args } = req.body;

  exec(`./my-tools/${command} ${args.join(' ')}`, (error, stdout, stderr) => {
    if (error) {
      return res.status(500).json({ error: stderr });
    }
    res.json({ output: stdout });
  });
});

app.listen(3000);
```

**In n8n Workflow:**
```json
{
  "nodes": [
    {
      "name": "HTTP Request",
      "type": "n8n-nodes-base.httpRequest",
      "parameters": {
        "method": "POST",
        "url": "https://<tool-api>.railway.app/tool/execute",
        "bodyParameters": {
          "command": "build-script",
          "args": ["--env", "production"]
        }
      }
    }
  ]
}
```

---

**B) Custom Node für wiederverwendbare Tools:**

```bash
# In Codespace
cd packages
pnpm @n8n/node-cli create

# Folge Wizard:
# - Node Name: "My Custom Tool"
# - Package Name: "@my-org/n8n-nodes-custom-tool"
# - Description: "Integrates my local tools"

# Code in packages/@my-org/n8n-nodes-custom-tool/
pnpm build

# In n8n.cloud: Installieren via Settings → Community Nodes
# In Self-Hosted: N8N_CUSTOM_EXTENSIONS=/path/to/custom-nodes
```

---

**C) Execute Command (nur Self-Hosted):**

```bash
# In Railway Environment Variables:
railway variables set NODES_EXCLUDE=""  # Alle Nodes aktivieren
railway variables set NODES_INCLUDE="n8n-nodes-base.executeCommand"
```

**In Workflow:**
```json
{
  "name": "Execute Command",
  "type": "n8n-nodes-base.executeCommand",
  "parameters": {
    "command": "/home/node/my-tools/build.sh {{ $json.env }}"
  }
}
```

⚠️ **Security:** Nur bei Self-Hosted + strikte Input-Validierung!

---

### Schritt 4: Lifecycle Workflow

```
┌──────────────────┐
│  1. ENTWICKLUNG  │  GitHub Codespaces
│  (mit AI)        │  - Code ändern
│                  │  - Tools testen (lokal)
│                  │  - Workflows entwickeln
└────────┬─────────┘
         │
         │ git push
         ▼
┌──────────────────┐
│  2. BUILD & TEST │  GitHub Actions (optional)
│                  │  - pnpm build
│                  │  - pnpm test
│                  │  - Docker Build
└────────┬─────────┘
         │
         │ auto-deploy
         ▼
┌──────────────────┐
│  3. STAGING      │  Railway Staging Environment
│                  │  - Test-Workflows
│                  │  - Tool-Integration testen
└────────┬─────────┘
         │
         │ manual promote
         ▼
┌──────────────────┐
│  4. PRODUCTION   │  Railway/n8n.cloud Production
│                  │  - 24/7 Runtime
│                  │  - Monitoring (Railway Logs)
│                  │  - Backups (PostgreSQL Snapshots)
└──────────────────┘
```

---

## 🔐 Secrets & Environment Management

### Codespace (Development)
```bash
# Secrets über GitHub Codespace Secrets:
# Settings → Codespaces → Secrets

# Oder lokal in Codespace:
echo 'export MY_API_KEY="xxx"' >> ~/.bashrc
```

### Railway (Production)
```bash
# Secrets als Railway Variables
railway variables set OPENAI_API_KEY=sk-...
railway variables set DATABASE_ENCRYPTION_KEY=$(openssl rand -hex 32)

# Oder via Railway Dashboard:
# Project → Variables → Add Variable
```

### n8n Cloud
- **n8n UI:** Settings → Credentials → Add Credential
- **Environment Variables:** Nicht direkt möglich, nutze Credentials

---

## 📊 Monitoring & Logs

### Railway
```bash
# Live Logs
railway logs

# Metrics
railway open  # → Dashboard → Metrics
```

### n8n Cloud
- Dashboard → Executions → Logs
- Fehler automatisch per E-Mail

### Self-Hosted Monitoring (optional)
- **Sentry:** Error Tracking (n8n hat Sentry-Integration)
- **Prometheus + Grafana:** Metriken
- **Better Uptime:** Uptime Monitoring

---

## 💰 Kosten-Übersicht

| Service | Kostenlos | Bezahlt | Empfehlung |
|---------|-----------|---------|------------|
| **GitHub Codespaces** | 60h/Monat | $0.18/h (4-core) | Start mit Free, dann Pro |
| **n8n Cloud** | 14 Tage Trial | $20-50/Monat | Für schnellen Start |
| **Railway** | $5/Monat Credit | $0.000231/GB-s | **Best Value** |
| **Render** | 750h/Monat Free | $7/Monat | Alternative zu Railway |
| **Fly.io** | 3GB RAM Free | $0.02/h | Günstig bei niedriger Last |

**Empfohlener Start:** GitHub Free (60h) + Railway Hobby ($5) = **~$5/Monat**

---

## 🛠️ Erweiterte Setups

### Multi-Environment mit Railway

```bash
# Staging
railway environment create staging
railway environment select staging
railway up

# Production
railway environment create production
railway environment select production
railway up
```

### Queue Mode für Skalierung

```bash
# In Railway: Zwei Services
# 1. Main (Web)
railway variables set EXECUTIONS_MODE=queue
railway variables set QUEUE_BULL_REDIS_HOST=<redis-host>

# 2. Worker (Background)
railway add  # Neuer Service
railway variables set EXECUTIONS_MODE=queue
railway run --service worker n8n worker
```

### Custom Domain

```bash
# Railway
railway domain  # Generiert Subdomain
railway domain add custom.example.com

# DNS: CNAME → <project>.up.railway.app
```

---

## 🎓 Nächste Schritte

### Heute (30 Min):
1. ✅ Codespace starten
2. ✅ Railway-Account erstellen
3. ✅ Ersten Workflow in Codespace testen
4. ✅ Deploy nach Railway

### Diese Woche:
- [ ] Tool-API entwickeln und deployen
- [ ] Workflow-Templates für deine Tools
- [ ] Monitoring einrichten
- [ ] Backup-Strategie (Railway PostgreSQL Snapshots)

### Später:
- [ ] Custom Nodes für oft genutzte Tools
- [ ] CI/CD Pipeline (GitHub Actions → Railway)
- [ ] Multi-Environment Setup
- [ ] Team-Zugriff konfigurieren

---

## 📚 Ressourcen

- [n8n Docs: Self-Hosting](https://docs.n8n.io/hosting/)
- [Railway Docs](https://docs.railway.app/)
- [GitHub Codespaces Docs](https://docs.github.com/en/codespaces)
- [n8n Custom Nodes Guide](https://docs.n8n.io/integrations/creating-nodes/)
- [n8n Community Forum](https://community.n8n.io)

---

**Fragen? Nächste Schritte unklar?** Sag Bescheid, dann setzen wir den ersten Deploy gemeinsam um! 🚀
