// Carga dos dados. Troque a base da URL se você usar um fork.
// Em Aura, LOAD CSV aceita URL pública. Em Desktop, você também pode usar file:///.
:param base => 'https://raw.githubusercontent.com/MatheusEduGarcia/neo4j-music-recommendation/main/data/';

// 1. Artistas
LOAD CSV WITH HEADERS FROM $base + 'artists.csv' AS row
MERGE (a:Artist {id: row.id})
SET a.name = row.name;

// 2. Músicas, gêneros e ligações com artista e gênero
LOAD CSV WITH HEADERS FROM $base + 'songs.csv' AS row
MERGE (s:Song {id: row.id})
SET s.title = row.title, s.year = toInteger(row.year)
MERGE (g:Genre {name: row.genre})
MERGE (a:Artist {id: row.artist_id})
MERGE (s)-[:PERFORMED_BY]->(a)
MERGE (s)-[:BELONGS_TO]->(g);

// 3. Usuários
LOAD CSV WITH HEADERS FROM $base + 'users.csv' AS row
MERGE (u:User {id: row.id})
SET u.name = row.name;

// 4. Audições (propriedade plays fica no relacionamento)
LOAD CSV WITH HEADERS FROM $base + 'listens.csv' AS row
MATCH (u:User {id: row.user_id})
MATCH (s:Song {id: row.song_id})
MERGE (u)-[l:LISTENED]->(s)
SET l.plays = toInteger(row.plays);

// 5. Amizades
LOAD CSV WITH HEADERS FROM $base + 'follows.csv' AS row
MATCH (u:User {id: row.user_id})
MATCH (f:User {id: row.friend_id})
MERGE (u)-[:FOLLOWS]->(f);
