# ⚡ n8n Cloud Quick Start Cheat Sheet

## 🎯 Heute in 30 Minuten live gehen

### Option 1: GitHub Codespaces (Development)
```bash
# 1. Codespace erstellen
gh codespace create --repo HB4343/n8n

# 2. Nach Auto-Build: n8n starten
./scripts/dev-start.sh

# 3. Öffne: https://<codespace>-5678.app.github.dev
```

### Option 2: Railway (Production 24/7)
```bash
# 1. Quick Deploy
./scripts/deploy-railway.sh

# 2. Oder manuell:
railway login
railway init
railway add postgresql
railway variables set N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)
pnpm build
railway up

# 3. Öffne: https://<projekt>.up.railway.app
```

---

## 🔧 Wichtigste Commands

### Development (Codespace)
```bash
pnpm dev              # Alle Packages inkl. Hot Reload
pnpm dev:fe           # Nur Frontend
pnpm dev:be           # Nur Backend
pnpm build            # Production Build
pnpm lint             # Code Quality Check
pnpm typecheck        # TypeScript Check
pnpm test             # Tests ausführen
```

### Railway Management
```bash
railway logs                    # Live Logs
railway logs --tail 100         # Letzte 100 Zeilen
railway variables               # Alle Environment Variables
railway variables set KEY=val   # Variable setzen
railway redeploy                # Neu deployen
railway open                    # Dashboard öffnen
railway status                  # Status prüfen
```

---

## 🔐 Essential Environment Variables

### n8n Core
```bash
N8N_ENCRYPTION_KEY=<32-byte-hex>     # Pflicht! openssl rand -hex 32
N8N_BASIC_AUTH_ACTIVE=true           # Login aktivieren
N8N_BASIC_AUTH_USER=admin            # Username
N8N_BASIC_AUTH_PASSWORD=<secure>     # Passwort
N8N_HOST=<deine-domain>              # Webhook-Host
WEBHOOK_URL=https://<deine-domain>   # Webhook-Base-URL
N8N_PROTOCOL=https                   # Für Production
NODE_ENV=production                  # Für Production
```

### Database (PostgreSQL)
```bash
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=<railway-host>
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=postgres
DB_POSTGRESDB_PASSWORD=<from-railway>
```

### Optional Features
```bash
EXECUTIONS_MODE=queue               # Queue Mode (für Skalierung)
QUEUE_BULL_REDIS_HOST=<redis-host> # Für Queue Mode
N8N_CUSTOM_EXTENSIONS=/path        # Custom Nodes Pfad
N8N_LOG_LEVEL=info                 # Logging: error|warn|info|debug
```

---

## 🛠️ Tool Integration Patterns

### 1. HTTP Request (empfohlen)
```bash
# Tool als API deployen → n8n HTTP Request Node nutzen
```

**Vorteile:** Entkoppelt, skalierbar, einfach zu debuggen

### 2. Execute Command (nur Self-Hosted)
```bash
railway variables set NODES_EXCLUDE=""
# ⚠️ Security-Risiko! Nur mit Validation
```

### 3. Custom Node
```bash
cd packages
pnpm @n8n/node-cli create
# Dann: pnpm build & N8N_CUSTOM_EXTENSIONS setzen
```

---

## 📊 Monitoring & Debugging

### Logs in Railway
```bash
railway logs | grep ERROR            # Nur Fehler
railway logs --json | jq             # JSON Format
railway logs --service worker        # Spezifischer Service
```

### n8n Debugging
```bash
# In Codespace
N8N_LOG_LEVEL=debug pnpm start

# In Railway
railway variables set N8N_LOG_LEVEL=debug
railway redeploy
```

### Health Checks
```bash
# n8n
curl https://<deine-domain>/healthz

# Tool API
curl https://<tool-api>/health
```

---

## 🚨 Quick Fixes

### Build Fehler
```bash
# Cache löschen
pnpm clean
rm -rf node_modules pnpm-lock.yaml
pnpm install
pnpm build > build.log 2>&1
tail -n 50 build.log
```

### Railway Deployment hängt
```bash
railway logs --tail 200
# Oft: Out of Memory → Upgrade Plan oder Build-Step in GitHub Actions
```

### Workflow funktioniert nicht
```bash
# 1. Execution Logs prüfen (n8n UI)
# 2. Environment Variables prüfen
railway variables | grep N8N
# 3. Credentials re-authentifizieren
```

### PostgreSQL Connection Error
```bash
# In Railway: Check Service Status
railway status

# Variables prüfen
railway variables | grep DB_

# Redeploy
railway redeploy
```

---

## 💰 Kosten im Blick

### GitHub Codespaces
```bash
# Usage prüfen
gh codespace list
gh api /user/codespaces --jq '.codespaces[] | {name, state, billable_owner}'

# Stoppen wenn nicht gebraucht
gh codespace stop
```

### Railway
```bash
# Dashboard öffnen → Billing Tab
railway open

# Services runterskalieren:
railway variables set RAILWAY_REPLICAS=1
```

---

## 🎓 Next Steps nach erstem Deploy

### Woche 1: Basis stabilisieren
- [ ] Backups einrichten (Railway PostgreSQL Snapshots)
- [ ] Monitoring (Railway Logs + Optional: Sentry)
- [ ] Erstes Tool via HTTP integrieren
- [ ] Custom Domain (optional)

### Woche 2: Workflows aufbauen
- [ ] Software-Lifecycle-Workflow (siehe examples/)
- [ ] Scheduled Maintenance Jobs
- [ ] Notifications (Slack/Email bei Errors)

### Woche 3: Skalierung
- [ ] Queue Mode aktivieren (Redis + Worker)
- [ ] Staging Environment
- [ ] CI/CD Pipeline (GitHub Actions → Railway)

---

## 📚 Links

- **Haupt-Guide:** `CLOUD_LIFECYCLE.md`
- **Tool Examples:** `examples/README.md`
- **n8n Docs:** https://docs.n8n.io
- **Railway Docs:** https://docs.railway.app
- **Support:** https://community.n8n.io

---

## 🆘 Hilfe gebraucht?

```bash
# In diesem Repo:
cat CLOUD_LIFECYCLE.md          # Detaillierte Anleitung
cat examples/README.md          # Tool-Integration
cat AGENTS.md                   # n8n Development Guidelines

# Community:
open https://community.n8n.io
```

**Konkrete Frage?** Schreib sie hier und ich helfe sofort weiter! 🚀
