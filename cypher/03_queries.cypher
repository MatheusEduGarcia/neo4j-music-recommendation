// ===== Perguntas de negócio =====

// Q1. Quais são as músicas mais ouvidas na plataforma?
MATCH (:User)-[l:LISTENED]->(s:Song)
RETURN s.title AS musica, sum(l.plays) AS total_audicoes
ORDER BY total_audicoes DESC
LIMIT 5;

// Q2. Filtragem colaborativa: o que recomendar para a Ana?
// Regra: músicas que usuários parecidos ouviram e a Ana não ouviu.
MATCH (ana:User {name: 'Ana'})-[:LISTENED]->(s:Song)<-[:LISTENED]-(outro:User)
WHERE outro <> ana
WITH ana, outro, count(DISTINCT s) AS musicas_em_comum
MATCH (outro)-[l:LISTENED]->(rec:Song)
WHERE NOT (ana)-[:LISTENED]->(rec)
RETURN rec.title AS recomendacao,
       sum(musicas_em_comum * l.plays) AS pontuacao
ORDER BY pontuacao DESC
LIMIT 5;

// Q3. Baseada em conteúdo: músicas do gênero favorito do usuário.
MATCH (u:User {name: 'Diego'})-[l:LISTENED]->(:Song)-[:BELONGS_TO]->(g:Genre)
WITH u, g, sum(l.plays) AS total
ORDER BY total DESC
LIMIT 1
MATCH (g)<-[:BELONGS_TO]-(rec:Song)
WHERE NOT (u)-[:LISTENED]->(rec)
RETURN g.name AS genero_favorito, rec.title AS recomendacao;

// Q4. Rede social: o que os amigos da Carla ouvem e ela não ouve?
MATCH (c:User {name: 'Carla'})-[:FOLLOWS]->(amigo:User)-[l:LISTENED]->(s:Song)
WHERE NOT (c)-[:LISTENED]->(s)
RETURN s.title AS musica, collect(DISTINCT amigo.name) AS amigos, sum(l.plays) AS audicoes
ORDER BY audicoes DESC;

// Q5. Quem são os usuários mais parecidos com o Bruno?
MATCH (b:User {name: 'Bruno'})-[:LISTENED]->(s:Song)<-[:LISTENED]-(outro:User)
RETURN outro.name AS usuario, count(s) AS musicas_em_comum
ORDER BY musicas_em_comum DESC;

// Q6. Artistas mais populares por gênero.
MATCH (u:User)-[l:LISTENED]->(s:Song)-[:PERFORMED_BY]->(a:Artist),
      (s)-[:BELONGS_TO]->(g:Genre)
RETURN g.name AS genero, a.name AS artista, sum(l.plays) AS audicoes
ORDER BY genero, audicoes DESC;

// Visualização: subgrafo da Ana com suas músicas e artistas.
MATCH p = (:User {name: 'Ana'})-[:LISTENED]->(:Song)-[:PERFORMED_BY]->(:Artist)
RETURN p;
