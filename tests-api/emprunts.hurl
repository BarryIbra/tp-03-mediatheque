# Emprunt nominal puis vérification enchaînée
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0002", "document": "L-00002" }
HTTP 201
[Captures]
code_document: jsonpath "$.document"
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00002"

GET {{base}}/api/documents/{{code_document}}
HTTP 200
[Asserts]
jsonpath "$.disponible" == false

# Corps JSON mal formé
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0002" }
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Adhérent inconnu
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "X-999", "document": "L-00002" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document inconnu
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0002", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document déjà emprunté
POST {{base}}/api/emprunts
Content-Type: application/json
{ "adherent": "A-0003", "document": "L-00002" }
HTTP 409
[Asserts]
jsonpath "$.erreur" exists
