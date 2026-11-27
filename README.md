# Recomendação de músicas com grafos (Neo4j)

Este projeto mostra como um banco de grafos recomenda músicas.
Ele usa Neo4j e Cypher. O projeto faz parte do bootcamp Neo4j Certified Professional da DIO.

## Contexto do problema

Uma plataforma de música quer sugerir novas faixas para cada usuário.
A sugestão depende de quem ouve o quê, de quem segue quem e do gênero de cada música.

## Por que usar grafos

- A pergunta "quem ouviu o que eu ouvi e mais o quê?" é um caminho de 3 saltos.
- Em SQL, essa pergunta exige vários JOINs. Em Cypher, ela é um único padrão.
- Relacionamentos guardam dados. A propriedade `plays` fica em `LISTENED`.
- O modelo cresce sem mudar tabelas. Para adicionar "álbum", crie um novo label.

## Modelo do grafo

```
(User)-[:LISTENED {plays}]->(Song)-[:PERFORMED_BY]->(Artist)
(Song)-[:BELONGS_TO]->(Genre)
(User)-[:FOLLOWS]->(User)
```

| Label | Propriedades |
|---|---|
| User | id, name |
| Song | id, title, year |
| Artist | id, name |
| Genre | name |

![Modelo do grafo](docs/modelo.svg)

## Dataset

A pasta `data/` tem uma amostra pequena em CSV:

| Arquivo | Conteúdo | Linhas |
|---|---|---|
| artists.csv | artistas | 11 |
| songs.csv | músicas, artista e gênero | 15 |
| users.csv | usuários | 6 |
| listens.csv | usuário, música e número de audições | 24 |
| follows.csv | quem segue quem | 6 |

## Como executar

1. Crie uma instância no Neo4j Aura Free ou abra o Neo4j Desktop.
2. Abra o Neo4j Browser.
3. Rode `cypher/01_schema.cypher`.
4. Rode `cypher/02_load.cypher`.
5. Rode as queries de `cypher/03_queries.cypher` uma a uma.
6. Para limpar o banco, rode `cypher/04_clean.cypher`.

Se você usa um fork, troque o valor de `:param base` no arquivo de carga.

## Queries de negócio

| # | Pergunta | Técnica |
|---|---|---|
| Q1 | Quais músicas têm mais audições? | agregação com `sum` |
| Q2 | O que recomendar para a Ana? | filtragem colaborativa |
| Q3 | Que músicas do gênero favorito o Diego ainda não ouviu? | baseada em conteúdo |
| Q4 | O que os amigos da Carla ouvem? | rede social |
| Q5 | Quem se parece com o Bruno? | similaridade por músicas em comum |
| Q6 | Quais artistas lideram em cada gênero? | agregação por gênero |

### Como a Q2 funciona

1. Ache os usuários que ouviram as mesmas músicas que a Ana.
2. Conte as músicas em comum de cada usuário. Esse número é o peso.
3. Pegue as músicas desses usuários que a Ana não ouviu.
4. Multiplique o peso pelo número de audições e some por música.
5. Ordene do maior para o menor.

## Problemas comuns

Estes são erros frequentes ao trabalhar com `LOAD CSV` e Neo4j Aura:

| Problema | Causa provável | Solução |
|---|---|---|
| `LOAD CSV` não acha o arquivo | caminho errado ou URL privada | use a URL `raw.githubusercontent.com` de um repositório público |
| Nós duplicados | uso de `CREATE` em vez de `MERGE` | use `MERGE` e constraints de unicidade |
| `plays` vem como texto | `LOAD CSV` lê tudo como string | converta com `toInteger()` |
| Aura Free pausou | 72 h sem uso | retome a instância no console |

## Próximos passos

- Adicionar álbum e data de audição.
- Usar a biblioteca Graph Data Science (GDS) para similaridade de nós.
- Medir a qualidade das recomendações.

## Referências

- [Neo4j GraphAcademy](https://graphacademy.neo4j.com)
- [Exemplos oficiais de grafos](https://github.com/neo4j-graph-examples)
- [Manual Cypher](https://neo4j.com/docs/cypher-manual/current/)
