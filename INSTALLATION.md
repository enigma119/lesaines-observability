# 📦 Installation complète de la stack d'observabilité

## ✅ Ce qui a été créé

Votre stack d'observabilité est maintenant prête avec:

### Services
- ✅ **Grafana** - Interface web sur ops.lesaines.me
- ✅ **Prometheus** - Métriques time-series
- ✅ **Loki** - Logs centralisés
- ✅ **Promtail** - Collecteur de logs
- ✅ **cAdvisor** - Métriques containers
- ✅ **Node Exporter** - Métriques serveur
- ✅ **Alertmanager** - Alertes configurables

### Configuration
- ✅ Alertes pré-configurées (CPU, mémoire, disque, containers)
- ✅ Rétention 30 jours pour métriques et logs
- ✅ Email alerts (Gmail) prêt à configurer
- ✅ Dashboards recommandés documentés
- ✅ Script de déploiement automatique

### Documentation
- ✅ README.md - Guide complet
- ✅ QUICKSTART.md - Démarrage rapide en 5 min
- ✅ DASHBOARDS.md - Guide des dashboards personnalisés
- ✅ CREDENTIALS.md - Tous les mots de passe

## 🚀 Étapes d'installation (15 minutes)

### 1. Préparer l'environnement

```bash
cd /Users/mac/Desktop/Activite_de_syntese/observability

# Copier .env
cp .env.example .env

# Le mot de passe Grafana est déjà configuré: Grafana2026!Ops
# Voir CREDENTIALS.md pour tous les identifiants
```

### 2. Configurer Gmail pour les alertes (optionnel)

Si vous voulez recevoir des alertes par email:

1. Va sur https://myaccount.google.com/apppasswords
2. Connecte-toi avec **tech.lesaines@gmail.com**
3. Clique sur "Sélectionner une application" → "Mail"
4. Clique sur "Sélectionner un appareil" → "Autre"
5. Entre "Alertes Les Aînés"
6. Clique sur "Générer"
7. **Copie le mot de passe de 16 caractères**
8. Dans le fichier `.env`, remplace:
   ```
   SMTP_AUTH_PASSWORD=your-gmail-app-password-here
   ```
   par:
   ```
   SMTP_AUTH_PASSWORD=le-mot-de-passe-copié
   ```

### 3. Déployer sur le serveur

```bash
# Rendre le script exécutable
chmod +x deploy.sh

# Déployer
./deploy.sh production
```

Le script va:
- Créer une archive des configurations
- L'uploader sur le serveur
- Démarrer tous les containers
- Afficher les URLs d'accès

### 4. Configurer Caddy pour ops.lesaines.me

Sur le serveur:

```bash
ssh deploy@15.235.127.35

# Ajouter à votre Caddyfile principal
nano ~/lesaines-backend/Caddyfile  # ou où se trouve votre Caddyfile
```

Ajouter cette configuration:

```caddy
ops.lesaines.me {
    reverse_proxy http://localhost:3002

    header {
        Strict-Transport-Security "max-age=31536000;"
        X-Content-Type-Options "nosniff"
        X-Frame-Options "DENY"
    }

    log {
        output file /var/log/caddy/ops.lesaines.me.log
        format json
    }
}
```

Recharger Caddy:

```bash
# Si Caddy tourne dans Docker
docker compose restart caddy

# Si Caddy tourne en service système
sudo systemctl reload caddy
```

### 5. Accéder à Grafana

1. Ouvre https://ops.lesaines.me
2. Connecte-toi avec:
   - **Utilisateur**: `admin`
   - **Mot de passe**: `Grafana2026!Ops`

### 6. Importer les dashboards

Dans Grafana:

1. Menu → **Dashboards** → **Import**

2. Importe ces dashboards par ID:

   | Dashboard | ID | Description |
   |-----------|-----|-------------|
   | Node Exporter Full | **1860** | Métriques serveur complètes |
   | Docker & Host | **10619** | Containers et système |
   | Loki Logs | **13639** | Visualisation logs |
   | cAdvisor | **14282** | Métriques containers détaillées |

3. Pour chaque dashboard:
   - Entre l'ID
   - Clique **Load**
   - Sélectionne **Prometheus** comme datasource
   - Clique **Import**

## 🎯 Vérification

### Vérifier que tout fonctionne

```bash
ssh deploy@15.235.127.35
cd ~/observability

# Voir tous les containers
docker compose ps

# Tous doivent être "Up" et "healthy"
# Si un container est "unhealthy", voir les logs:
docker compose logs <nom-du-service>
```

### Test des métriques

1. Dans Grafana → **Explore**
2. Datasource: **Prometheus**
3. Requête: `up`
4. ✅ Tous les services doivent être = 1 (up)

### Test des logs

1. Dans Grafana → **Explore**
2. Datasource: **Loki**
3. Requête: `{container=~"lesaines.*"}`
4. ✅ Vous devriez voir les logs de vos applications

## 📊 Prochaines étapes

1. ✅ Personnaliser les dashboards selon vos besoins
2. ✅ Configurer les alertes Slack/Discord si souhaité
3. ✅ Créer des dashboards personnalisés pour vos métriques métier
4. ✅ Configurer des backups automatiques
5. ✅ Documenter vos dashboards dans votre mémoire de maîtrise

## 🔐 Sécurité

**IMPORTANT pour la production:**

1. ✅ Le mot de passe Grafana est déjà changé (`Grafana2026!Ops`)
2. ✅ Gardez le fichier `CREDENTIALS.md` en sécurité (ne pas committer!)
3. ✅ Activez l'authentification 2FA dans Grafana:
   - Menu → Administration → Users → admin → Authentication → Two-factor auth
4. ⚠️ Optionnel: Ajoutez une authentification basique sur Caddy:
   ```caddy
   ops.lesaines.me {
       basicauth {
           admin $2a$14$hashed-password
       }
       # ... reste de la config
   }
   ```

## 🆘 Besoin d'aide?

1. **Quick start**: Voir [QUICKSTART.md](QUICKSTART.md)
2. **Guide complet**: Voir [README.md](README.md)
3. **Dashboards**: Voir [DASHBOARDS.md](DASHBOARDS.md)
4. **Identifiants**: Voir [CREDENTIALS.md](CREDENTIALS.md)

## 📞 Contacts

- **Email support**: tech.lesaines@gmail.com
- **Documentation Grafana**: https://grafana.com/docs/
- **Documentation Prometheus**: https://prometheus.io/docs/

---

✨ **Votre stack d'observabilité professionnelle est prête!**

Vous avez maintenant tout ce qu'il faut pour:
- 📊 Monitorer vos containers et serveur
- 📝 Centraliser et analyser vos logs
- 🔔 Recevoir des alertes en cas de problème
- 📈 Créer des rapports pour votre mémoire de maîtrise

**Bonne chance avec votre projet de maîtrise! 🎓**
