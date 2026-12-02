# Notes de livraison

## MED-301 — Démarrer l’API et l’appeler
- L’API est construite avec `mvnw package` et démarre sur le port 8080 avec le jar exécutable.
- Hurl 8.1.0 a été décompressé localement dans `C:\outils`.
- `tests-api/health.hurl` vérifie le statut `UP` et le `Content-Type` JSON.

## MED-302 — Tester l’API à partir du contrat
- Les tests Hurl couvrent les recherches, documents, emprunts, réservations et listes de réservations.
- Les tests vérifient les codes `400`, `404` et `409`, ainsi que la présence du champ `erreur`.
- Un enchaînement emprunt puis lecture du document réutilise le code capturé depuis la première réponse.
- Écart trouvé : les refus de réservation renvoyaient `200`. Correction dans `ServeurApi.java` pour renvoyer `409` avec le corps d’erreur JSON prévu.

## MED-303 — Les tests API dans la CI
- Le job `tests-api` dépend de `tests-unitaires` et s’exécute sur `ubuntu-24.04`.
- Hurl est installé avec la version exacte `8.1.0`, afin d’éviter des changements non reproductibles.
- Le job construit le jar, démarre l’API, attend `/health` pendant au plus 60 secondes, puis lance tous les tests Hurl.
- Les rapports JUnit et HTML sont publiés comme artefacts, y compris en cas d’échec ; les logs API sont affichés et publiés si le job échoue.

## MED-304 — Performance
- Avant correction : à 1 utilisateur, P95 73.85 ms et débit 16.83 req/s ; à 20 utilisateurs, P95 1027 ms et débit 19.69 req/s.
- L’Hurl germinal passait en 65 à 99 ms sur une seule requête : il ne révélait pas l’attente concurrente.
- Correction : les titres sont normalisés une fois à l’ajout ; la recherche prend un snapshot sûr du catalogue hors du verrou, sans modifier les ajouts synchronisés qui protègent contre les imports concurrents.
- Après correction : à 1 utilisateur, P95 4 ms et débit 257.73 req/s ; à 20 utilisateurs, P95 12 ms et débit 506.07 req/s.
- Le job `performance` relance JMeter avec 20 utilisateurs, lit `.Total.pct2ResTime` dans `statistics.json` et échoue dès que le P95 atteint ou dépasse 300 ms.

## MED-305 — Scan de sécurité ZAP
- Le job `securite-api` dépend de `tests-api`, construit puis démarre l’API sur `ubuntu-24.04` et lance ZAP baseline contre `http://localhost:8080`.
- `allow_issue_writing: false` empêche l’ouverture ou la mise à jour d’une issue GitHub ; `fail_action: true` rend les alertes bloquantes selon les règles.
- Correction CORS : seule l’origine `https://portail.ville-les-tilleuls.example` est autorisée, avec les méthodes et en-têtes nécessaires.
- Ajout de `X-Content-Type-Options: nosniff`, `Cache-Control: no-store`, CSP, `X-Frame-Options: DENY` et gestion préflight `OPTIONS`.
- Suppression des en-têtes révélant serveur ou runtime (`Server`, `X-Powered-By`).
- Le scan Docker n’a pas pu être exécuté localement car Docker Desktop n’était pas démarré ; le rapport réel doit être obtenu via la CI puis chaque alerte portée dans `.zap/rules.tsv` avec IGNORE justifié ou corrigée.

## MED-306 — Dépendances à jour
- `.github/dependabot.yml` surveille `maven` à la racine et `github-actions` une fois par semaine.
- Les mises à jour mineures et patch Maven/actions sont regroupées dans des Pull Requests dédiées ; les mises majeures restent individuelles.
- Position : ne pas activer un merge automatique aveugle pour les mises à jour correctives. Même une patch peut casser une API, modifier une commande ou introduire une dépendance compromise ; elle doit passer la CI complète, puis faire l’objet d’une revue rapide avant merge.
- Quand Dependabot ouvre une Pull Request, la CI vérifie surtout que le changement proposé reste compatible avec les tests actuels, les tests API, les seuils de performance et le scan ZAP : elle ne démontre ni la correction complète du fournisseur ni l’absence totale de vulnérabilité.
