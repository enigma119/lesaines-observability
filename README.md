# Stack d'Observabilité Les Aînés

Stack complète de monitoring et observabilité pour le projet Les Aînés utilisant Grafana, Prometheus, Loki, et plus.

## 📊 Composants

| Service | Port | Description |
|---------|------|-------------|
| **Grafana** | 3002 | Interface web principale - Dashboards et visualisation |
| **Prometheus** | 9090 | Collecte et stockage de métriques time-series |
| **Loki** | 3100 | Agrégation et requêtes de logs |
| **Promtail** | 9080 | Agent de collecte de logs |
| **cAdvisor** | 8080 | Métriques des containers Docker |
| **Node Exporter** | 9100 | Métriques du serveur (CPU, RAM, disque, réseau) |
| **Alertmanager** | 9093 | Gestion des alertes et notifications |

## 🚀 Installation

### 1. Pré-requis

- Docker et Docker Compose installés
- Accès SSH au serveur de production
- Sous-domaine `ops.lesaines.me` configuré

### 2. Configuration initiale

```bash
# Copier le fichier d'environnement
cp .env.example .env

# IMPORTANT: Éditer .env et changer le mot de passe Grafana
nano .env
# Changer GRAFANA_ADMIN_PASSWORD=un-mot-de-passe-fort
```

### 3. Déploiement sur le serveur

#### Option A: Déploiement automatique via GitHub Actions (recommandé)

1. Créer un workflow GitHub pour déployer la stack d'observabilité
2. Le workflow se déclenchera automatiquement lors des pushs

#### Option B: Déploiement manuel

```bash
# Se connecter au serveur
ssh deploy@15.235.127.35

# Créer le répertoire
mkdir -p ~/observability
cd ~/observability

# Copier les fichiers (depuis votre machine locale)
# Sur votre machine locale:
scp -r /Users/mac/Desktop/Activite_de_syntese/observability/* deploy@15.235.127.35:~/observability/

# Retour sur le serveur
# Créer le fichier .env
nano .env
# Ajouter: GRAFANA_ADMIN_PASSWORD=votre-mot-de-passe-fort

# Lancer la stack
docker compose up -d

# Vérifier que tous les containers sont UP
docker compose ps

# Voir les logs
docker compose logs -f
```

### 4. Configuration Caddy pour ops.lesaines.me

Ajouter cette configuration à votre Caddyfile principal:

```caddy
ops.lesaines.me {
    reverse_proxy grafana:3000

    # Authentification basique (optionnel mais recommandé)
    # basicauth {
    #     admin JDJhJDE0JHlvdXItaGFzaGVkLXBhc3N3b3Jk
    # }

    # Headers de sécurité
    header {
        Strict-Transport-Security "max-age=31536000;"
        X-Content-Type-Options "nosniff"
        X-Frame-Options "DENY"
        Referrer-Policy "no-referrer-when-downgrade"
    }

    # Logs
    log {
        output file /var/log/caddy/ops.lesaines.me.log
        format json
    }
}
```

Ou si vous utilisez docker-compose pour Caddy, ajouter ce service au réseau monitoring:

```yaml
# Dans votre docker-compose principal
services:
  caddy:
    # ... configuration existante
    networks:
      - default
      - monitoring  # Ajouter cette ligne

networks:
  monitoring:
    external: true
```

Puis redémarrer Caddy:

```bash
docker compose restart caddy
# ou
systemctl reload caddy
```

## 🔐 Accès à Grafana

1. **URL**: https://ops.lesaines.me
2. **Utilisateur**: `admin`
3. **Mot de passe**: celui défini dans `.env` (variable `GRAFANA_ADMIN_PASSWORD`)

## 📈 Dashboards recommandés

Une fois connecté à Grafana, importez ces dashboards officiels:

### 1. Docker & Containers
- **Node Exporter Full**: Dashboard ID `1860`
  ```
  Grafana → Dashboards → Import → 1860
  ```

- **Docker Container & Host Metrics**: Dashboard ID `10619`
  ```
  Grafana → Dashboards → Import → 10619
  ```

- **cAdvisor**: Dashboard ID `14282`
  ```
  Grafana → Dashboards → Import → 14282
  ```

### 2. Logs
- **Loki Logs**: Dashboard ID `13639`
  ```
  Grafana → Dashboards → Import → 13639
  ```

### 3. PostgreSQL (si vous activez postgres_exporter)
- **PostgreSQL Database**: Dashboard ID `9628`

### 4. Redis (si vous activez redis_exporter)
- **Redis**: Dashboard ID `11835`

## 🔔 Configuration des alertes

### Email (Gmail)

1. Créer un mot de passe d'application Gmail
2. Éditer `alertmanager/alertmanager.yml`:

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
        subject: '[CRITICAL] {{ .GroupLabels.alertname }}'
```

3. Redémarrer Alertmanager:
```bash
docker compose restart alertmanager
```

### Slack

1. Créer un Incoming Webhook Slack
2. Éditer `alertmanager/alertmanager.yml`:

```yaml
receivers:
  - name: 'critical'
    slack_configs:
      - api_url: 'https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK'
        channel: '#alertes'
        title: '{{ .GroupLabels.alertname }}'
```

### Discord

1. Créer un Webhook Discord
2. Éditer `alertmanager/alertmanager.yml`:

```yaml
receivers:
  - name: 'critical'
    discord_configs:
      - webhook_url: 'https://discord.com/api/webhooks/YOUR/WEBHOOK'
```

## 📊 Métriques disponibles

### Serveur (Node Exporter)
- CPU: Utilisation, charge système
- Mémoire: RAM utilisée/disponible, swap
- Disque: Espace utilisé/libre, I/O
- Réseau: Bande passante, paquets, erreurs
- Système: Uptime, nombre de processus

### Containers (cAdvisor)
- CPU usage par container
- Mémoire usage par container
- Réseau par container
- Disque I/O par container
- Nombre de restarts

### Application (si instrumentée)
- Requêtes HTTP (count, latence, erreurs)
- Connexions DB
- Cache hits/misses
- Métriques business personnalisées

## 🔍 Exploration des logs

### Dans Grafana → Explore → Loki

**Exemples de requêtes LogQL:**

```logql
# Tous les logs d'un container spécifique
{container="lesaines-api-1"}

# Logs d'erreur
{container="lesaines-api-1"} |= "error" or "ERROR"

# Logs HTTP 5xx
{container="lesaines-api-1"} |~ "HTTP/[0-9.]+ 5[0-9]{2}"

# Logs des dernières 5 minutes avec filtre
{container="lesaines-api-1"} |= "authentication" | json

# Logs groupés par service
{project="lesaines"} | json | line_format "{{.service}}: {{.message}}"
```

## 🛠️ Maintenance

### Vérifier l'état des services

```bash
# État des containers
docker compose ps

# Logs en temps réel
docker compose logs -f

# Logs d'un service spécifique
docker compose logs -f grafana
```

### Redémarrer un service

```bash
docker compose restart grafana
```

### Mettre à jour les images

```bash
# Pull les dernières versions
docker compose pull

# Redémarrer avec les nouvelles images
docker compose up -d
```

### Backup des données

```bash
# Backup Grafana
docker compose exec grafana tar czf /tmp/grafana-backup.tar.gz /var/lib/grafana
docker cp observability-grafana-1:/tmp/grafana-backup.tar.gz ./backups/

# Backup Prometheus
docker compose exec prometheus tar czf /tmp/prometheus-backup.tar.gz /prometheus
docker cp observability-prometheus-1:/tmp/prometheus-backup.tar.gz ./backups/

# Backup Loki
docker compose exec loki tar czf /tmp/loki-backup.tar.gz /loki
docker cp observability-loki-1:/tmp/loki-backup.tar.gz ./backups/
```

### Nettoyage (si nécessaire)

```bash
# Arrêter tous les services
docker compose down

# Supprimer les volumes (ATTENTION: perte de données!)
docker compose down -v

# Nettoyer les images non utilisées
docker image prune -a
```

## 📝 Rétention des données

| Service | Rétention par défaut | Configurable dans |
|---------|---------------------|-------------------|
| Prometheus | 30 jours | `prometheus.yml` → `--storage.tsdb.retention.time` |
| Loki | 30 jours | `loki-config.yml` → `limits_config.retention_period` |
| Grafana | Permanent | Dashboards et configurations |

## 🔒 Sécurité

### Bonnes pratiques

1. **Changer les mots de passe par défaut**
   ```bash
   # Dans .env
   GRAFANA_ADMIN_PASSWORD=un-mot-de-passe-tres-fort
   ```

2. **Activer l'authentification sur Caddy** (optionnel)
   ```caddy
   basicauth {
       admin $2a$14$hashed-password
   }
   ```

3. **Limiter l'accès réseau**
   - Utiliser un VPN
   - Whitelist d'IPs dans Caddy
   - Authentification 2FA dans Grafana

4. **Backups réguliers**
   - Automatiser les backups avec cron
   - Stocker hors du serveur

5. **Mises à jour régulières**
   ```bash
   docker compose pull
   docker compose up -d
   ```

## 🐛 Dépannage

### Grafana n'est pas accessible

```bash
# Vérifier que le container tourne
docker ps | grep grafana

# Voir les logs
docker logs grafana

# Vérifier la configuration Caddy
docker logs lesaines-caddy-1 | grep ops.lesaines.me
```

### Pas de métriques dans Prometheus

```bash
# Vérifier les targets
curl http://localhost:9090/api/v1/targets

# Vérifier que les exporters fonctionnent
curl http://localhost:9100/metrics  # Node Exporter
curl http://localhost:8080/metrics  # cAdvisor
```

### Pas de logs dans Loki

```bash
# Vérifier Promtail
docker logs promtail

# Tester la connexion à Loki
curl http://localhost:3100/ready
```

### Container en "unhealthy"

```bash
# Voir les health checks
docker inspect <container-name> | grep -A 20 Health

# Redémarrer le container
docker compose restart <service-name>
```

## 📚 Ressources

- [Documentation Grafana](https://grafana.com/docs/)
- [Documentation Prometheus](https://prometheus.io/docs/)
- [Documentation Loki](https://grafana.com/docs/loki/latest/)
- [Dashboards communautaires](https://grafana.com/grafana/dashboards/)
- [PromQL cheat sheet](https://promlens.com/promql-cheat-sheet/)
- [LogQL cheat sheet](https://megamorf.gitlab.io/cheat-sheets/loki/)

## 🆘 Support

Pour toute question ou problème:
1. Consulter cette documentation
2. Vérifier les logs: `docker compose logs`
3. Consulter la documentation officielle
4. Ouvrir une issue sur le repo GitHub

---

**Version**: 1.0.0
**Dernière mise à jour**: 2026-11-27
**Maintenu par**: Équipe Les Aînés
