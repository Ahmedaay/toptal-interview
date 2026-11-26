POST {{host}}/api/users
{
  "user": {
    "username": "auth_{{uid}}",
    "email": "auth_{{uid}}@example.com",
    "password": "Passw0rd!{{uid}}"
  }
}
HTTP 201
[Asserts]
jsonpath "$.user.username" == "auth_{{uid}}"
jsonpath "$.user.email" == "auth_{{uid}}@example.com"
jsonpath "$.user.token" isString

POST {{host}}/api/users
{
  "user": {
    "username": "auth_{{uid}}",
    "email": "auth_{{uid}}@example.com",
    "password": "Passw0rd!{{uid}}"
  }
}
HTTP 422

POST {{host}}/api/users/login
{
  "user": {
    "email": "auth_{{uid}}@example.com",
    "password": "Passw0rd!{{uid}}"
  }
}
HTTP 200
[Captures]
token: jsonpath "$.user.token"
[Asserts]
jsonpath "$.user.username" == "auth_{{uid}}"

POST {{host}}/api/users/login
{
  "user": {
    "email": "auth_{{uid}}@example.com",
    "password": "wrong-password"
  }
}
HTTP 403

GET {{host}}/api/user
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.user.email" == "auth_{{uid}}@example.com"

PUT {{host}}/api/user
Authorization: Token {{token}}
{
  "user": {
    "bio": "bio for {{uid}}"
  }
}
HTTP 200
[Asserts]
jsonpath "$.user.bio" == "bio for {{uid}}"

GET {{host}}/api/user
HTTP 401
