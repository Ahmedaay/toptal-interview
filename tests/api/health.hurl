GET {{host}}/api/health
HTTP 200
[Asserts]
jsonpath "$.status" == "ok"
jsonpath "$.version" exists

GET {{host}}/
HTTP 200
[Asserts]
header "Content-Type" contains "text/html"
body contains "<app-root"
