# 🚀 Guide de démarrage rapide

## Installation en 5 minutes

### 1. Configuration

```bash
# Copier le fichier d'environnement
cp .env.example .env

# Éditer .env et changer le mot de passe
nano .env
# Changer: GRAFANA_ADMIN_PASSWORD=VotreMotDePasseFort123!
```

### 2. Déploiement automatique

```bash
# Rendre le script exécutable
chmod +x deploy.sh

# Déployer sur le serveur
./deploy.sh production
```

### 3. Configuration Caddy

Connectez-vous au serveur et ajoutez cette configuration à votre Caddyfile:

```bash
ssh deploy@15.235.127.35

# Éditer le Caddyfile principal
nano ~/lesaines-backend/Caddyfile  # ou l'emplacement de votre Caddyfile
```

Ajouter:

```caddy
ops.lesaines.me {
    reverse_proxy http://localhost:3002

    header {
        Strict-Transport-Security "max-age=31536000;"
        X-Content-Type-Options "nosniff"
        X-Frame-Options "DENY"
    }
}
```

Recharger Caddy:

```bash
docker compose restart caddy
# ou
systemctl reload caddy
```

### 4. Accéder à Grafana

1. Ouvrez https://ops.lesaines.me
2. Connectez-vous avec:
   - **Utilisateur**: `admin`
   - **Mot de passe**: celui défini dans `.env`

### 5. Importer des dashboards

Dans Grafana:

1. **Menu** → **Dashboards** → **Import**

2. Importez ces dashboards (par ID):
   - `1860` - Node Exporter Full
   - `10619` - Docker Container & Host Metrics
   - `13639` - Loki Logs

3. Pour chaque dashboard:
   - Entrez l'ID
   - Cliquez **Load**
   - Sélectionnez **Prometheus** comme datasource
   - Cliquez **Import**

## ✅ Vérification

### Vérifier que tout fonctionne

```bash
# Sur le serveur
ssh deploy@15.235.127.35

cd ~/observability

# Voir l'état des containers
docker compose ps

# Tous doivent être "Up" et "healthy"
```

### Vérifier les métriques

1. Dans Grafana → **Explore**
2. Sélectionnez **Prometheus**
3. Requête: `up`
4. Vous devriez voir tous les services = 1 (up)

### Vérifier les logs

1. Dans Grafana → **Explore**
2. Sélectionnez **Loki**
3. Requête: `{container="lesaines-api-1"}`
4. Vous devriez voir les logs de votre API

## 🔔 Configurer les alertes (optionnel)

### Email via Gmail

1. Créez un [mot de passe d'application Gmail](https://myaccount.google.com/apppasswords)

2. Éditez `alertmanager/alertmanager.yml`:

```yaml
global:
  smtp_smarthost: 'smtp.gmail.com:587'
  smtp_from: 'votre-email@gmail.com'
  smtp_auth_username: 'votre-email@gmail.com'
  smtp_auth_password: 'votre-mot-de-passe-app'

receivers:
  - name: 'critical'
    email_configs:
      - to: 'admin@lesaines.me'
```

3. Redémarrez Alertmanager:

```bash
ssh deploy@15.235.127.35
cd ~/observability
docker compose restart alertmanager
```

## 📊 Dashboards recommandés

| Dashboard | ID | Description |
|-----------|-----|-------------|
| Node Exporter Full | 1860 | Métriques complètes du serveur |
| Docker & Host Metrics | 10619 | Containers et système |
| Loki Logs | 13639 | Visualisation des logs |
| cAdvisor | 14282 | Métriques détaillées containers |
| PostgreSQL | 9628 | Monitoring PostgreSQL |
| Redis | 11835 | Monitoring Redis |

## 🛠️ Commandes utiles

```bash
# Voir les logs en temps réel
docker compose logs -f

# Redémarrer tous les services
docker compose restart

# Voir l'utilisation des ressources
docker stats

# Mettre à jour les images
docker compose pull && docker compose up -d
```

## 🆘 Problèmes courants

### Grafana pas accessible

```bash
# Vérifier que le container tourne
docker ps | grep grafana

# Voir les logs
docker logs grafana
```

### Pas de métriques

```bash
# Vérifier Prometheus targets
curl http://localhost:9090/api/v1/targets | jq .

# Vérifier Node Exporter
curl http://localhost:9100/metrics | head
```

### Container "unhealthy"

```bash
# Voir le problème
docker inspect <container-name> | grep -A 20 Health

# Redémarrer
docker compose restart <service>
```

## 📚 Prochaines étapes

1. ✅ Personnaliser les dashboards
2. ✅ Configurer les alertes email/Slack
3. ✅ Ajouter des métriques applicatives custom
4. ✅ Configurer la rétention des données
5. ✅ Mettre en place des backups automatiques

---

**Besoin d'aide?** Consultez le [README.md](README.md) complet pour plus de détails.
