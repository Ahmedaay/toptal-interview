POST {{host}}/api/users
{
  "user": {
    "username": "writer_{{uid}}",
    "email": "writer_{{uid}}@example.com",
    "password": "Passw0rd!{{uid}}"
  }
}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/users
{
  "user": {
    "username": "reader_{{uid}}",
    "email": "reader_{{uid}}@example.com",
    "password": "Passw0rd!{{uid}}"
  }
}
HTTP 201
[Captures]
reader_token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{
  "article": {
    "title": "Pipeline test {{uid}}",
    "description": "Created by the API test suite",
    "body": "Body of the test article",
    "tagList": ["cd-{{uid}}", "testing"]
  }
}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"
[Asserts]
jsonpath "$.article.title" == "Pipeline test {{uid}}"
jsonpath "$.article.tagList" count == 2
jsonpath "$.article.favorited" == false
jsonpath "$.article.author.username" == "writer_{{uid}}"

GET {{host}}/api/articles/{{slug}}
HTTP 200
[Asserts]
jsonpath "$.article.slug" == "{{slug}}"
jsonpath "$.article.body" == "Body of the test article"

GET {{host}}/api/articles?author=writer_{{uid}}
Authorization: Token {{token}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles[0].slug" == "{{slug}}"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{
  "article": {
    "body": "Updated body"
  }
}
HTTP 200
[Asserts]
jsonpath "$.article.body" == "Updated body"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{reader_token}}
{
  "article": {
    "body": "Not my article"
  }
}
HTTP 403

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 0

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{reader_token}}
{
  "comment": {
    "body": "Comment from {{uid}}"
  }
}
HTTP 200
[Captures]
comment_id: jsonpath "$.comment.id"
[Asserts]
jsonpath "$.comment.body" == "Comment from {{uid}}"

GET {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1

DELETE {{host}}/api/articles/{{slug}}/comments/{{comment_id}}
Authorization: Token {{reader_token}}
HTTP 200

POST {{host}}/api/profiles/writer_{{uid}}/follow
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == true

GET {{host}}/api/articles/feed
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].slug" == "{{slug}}"

DELETE {{host}}/api/profiles/writer_{{uid}}/follow
Authorization: Token {{reader_token}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == false

GET {{host}}/api/tags
HTTP 200
[Asserts]
jsonpath "$.tags" isCollection

DELETE {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
HTTP 204

GET {{host}}/api/articles/{{slug}}
HTTP 404
