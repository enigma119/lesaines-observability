# 📊 Dashboards personnalisés Les Aînés

Guide pour créer des dashboards personnalisés pour votre application.

## 🎯 Métriques clés à surveiller

### Application (Backend NestJS)

#### Requêtes HTTP
- Nombre de requêtes par endpoint
- Latence moyenne/p95/p99
- Taux d'erreur (4xx, 5xx)
- Requêtes par seconde

#### Base de données
- Connexions actives
- Temps de réponse des requêtes
- Nombre de transactions
- Cache hits/misses

#### Authentification
- Tentatives de connexion
- Connexions réussies/échouées
- Sessions actives
- Tokens expirés

#### Business metrics
- Membres inscrits (total, nouveaux)
- Témoignages soumis
- Événements créés
- Emails envoyés

### Frontend (Next.js)

- Pages vues
- Temps de chargement
- Erreurs JavaScript
- Core Web Vitals

### Infrastructure

- CPU par service
- Mémoire par service
- Réseau par service
- Disque I/O

## 📋 Requêtes PromQL utiles

### Containers

```promql
# CPU usage par container
rate(container_cpu_usage_seconds_total{name=~"lesaines.*"}[5m])

# Mémoire usage par container
container_memory_usage_bytes{name=~"lesaines.*"}

# Trafic réseau par container
rate(container_network_receive_bytes_total{name=~"lesaines.*"}[5m])
```

### Serveur

```promql
# CPU total
100 - (avg by (instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Mémoire disponible
node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100

# Disque utilisé
100 - ((node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"}) * 100)

# Load average
node_load1
```

### Application (si instrumentée)

```promql
# Requêtes HTTP par seconde
rate(http_requests_total[5m])

# Latence p95
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Taux d'erreur
rate(http_requests_total{status=~"5.."}[5m]) / rate(http_requests_total[5m]) * 100

# DB connections
db_connections_active
```

## 📝 Requêtes LogQL utiles

### Logs d'erreur

```logql
# Toutes les erreurs
{container=~"lesaines.*"} |= "error" or "ERROR"

# Erreurs HTTP 5xx
{container="lesaines-api-1"} |~ "HTTP/[0-9.]+ 5[0-9]{2}"

# Erreurs de base de données
{container="lesaines-api-1"} |= "database" |= "error"

# Erreurs d'authentification
{container="lesaines-api-1"} |= "auth" |= "failed"
```

### Logs d'accès

```logql
# Requêtes lentes (> 1s)
{container="lesaines-api-1"} | json | duration > 1s

# Requêtes par endpoint
{container="lesaines-api-1"} | json | line_format "{{.method}} {{.path}}"

# IPs les plus actives
{container="lesaines-api-1"} | json | line_format "{{.ip}}"
```

### Logs métier

```logql
# Connexions réussies
{container="lesaines-api-1"} |= "login" |= "successful"

# Emails envoyés
{container="lesaines-api-1"} |= "email" |= "sent"

# Témoignages créés
{container="lesaines-api-1"} |= "testimonial" |= "created"
```

## 🎨 Exemple de dashboard personnalisé

### Dashboard "Vue d'ensemble Les Aînés"

**Panels recommandés:**

1. **Row: Santé générale**
   - Uptime de tous les services
   - CPU total du serveur
   - Mémoire disponible
   - Espace disque

2. **Row: Backend API**
   - Requêtes/sec
   - Latence moyenne
   - Taux d'erreur
   - Connexions DB actives

3. **Row: Containers**
   - CPU par container
   - Mémoire par container
   - Statut (up/down)
   - Restart count

4. **Row: Business Metrics**
   - Membres actifs (gauge)
   - Nouvelles inscriptions (time series)
   - Témoignages publiés (time series)
   - Emails envoyés (counter)

5. **Row: Erreurs récentes**
   - Logs panel avec erreurs des dernières 24h
   - Top 10 des erreurs par type

### JSON du dashboard (exemple)

Créez un fichier `grafana/provisioning/dashboards/lesaines-overview.json`:

```json
{
  "dashboard": {
    "title": "Les Aînés - Vue d'ensemble",
    "panels": [
      {
        "title": "Services Up",
        "type": "stat",
        "targets": [
          {
            "expr": "sum(up{job=~\"lesaines.*\"})"
          }
        ]
      },
      {
        "title": "CPU Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "100 - (avg(irate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100)"
          }
        ]
      }
    ]
  }
}
```

## 🔍 Variables de dashboard

Pour rendre vos dashboards dynamiques:

### Variable: Container

```
Query: label_values(container_name)
Regex: /lesaines.*/
```

### Variable: Environnement

```
Values: production,staging,development
```

### Variable: Time Range

```
auto,5m,15m,1h,6h,12h,24h,7d,30d
```

## 📌 Tips

1. **Utilisez des Row pour organiser** - Groupez les panels par thème
2. **Configurez des seuils** - Rouge > 90%, Orange > 75%, Vert < 75%
3. **Ajoutez des descriptions** - Expliquez ce que montre chaque panel
4. **Utilisez des variables** - Pour filtrer par service, container, etc.
5. **Configurez des liens** - Liens entre dashboards pour navigation facile
6. **Sauvegardez en JSON** - Versionnez vos dashboards dans Git

## 🎓 Ressources

- [Grafana Dashboard Best Practices](https://grafana.com/docs/grafana/latest/dashboards/build-dashboards/best-practices/)
- [PromQL Examples](https://prometheus.io/docs/prometheus/latest/querying/examples/)
- [LogQL Cheat Sheet](https://megamorf.gitlab.io/cheat-sheets/loki/)
- [Community Dashboards](https://grafana.com/grafana/dashboards/)

---

**Pro tip**: Commencez simple avec 3-4 métriques clés, puis ajoutez progressivement plus de détails selon vos besoins!
