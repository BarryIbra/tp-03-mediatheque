# Réservation nominale
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0002", "document": "L-00001" }
HTTP 201
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00001"
jsonpath "$.statut" == "EN_ATTENTE"

# Liste des réservations
GET {{base}}/api/adherents/A-0002/reservations
HTTP 200
[Asserts]
jsonpath "$" count >= 1

# Adhérent inconnu en lecture
GET {{base}}/api/adherents/X-999/reservations
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Adhérent inconnu en réservation
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "X-999", "document": "L-00001" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document disponible en rayon
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0003", "document": "V-00001" }
HTTP 409
[Asserts]
jsonpath "$.erreur" exists

# Document inconnu
POST {{base}}/api/reservations
Content-Type: application/json
{ "adherent": "A-0002", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists
