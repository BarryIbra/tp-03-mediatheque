# Recherche nominale
GET {{base}}/api/documents?titre=jardin
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$" count <= 20

# Paramètre trop court
GET {{base}}/api/documents?titre=ab
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Document nominal
GET {{base}}/api/documents/L-00001
HTTP 200
[Asserts]
jsonpath "$.code" == "L-00001"

# Document inconnu
GET {{base}}/api/documents/X-99999
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Recherche d'un titre absent, exigence de performance
GET {{base}}/api/documents?titre=germinal
HTTP 200
[Asserts]
duration < 300
jsonpath "$" count == 0
