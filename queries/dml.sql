-- Получить все матчи конкретной лиги с именами команд
SELECT m.id, m.match_date,
       ht.name AS home_team, at.name AS away_team
FROM Match m
INNER JOIN Team ht ON m.home_team_id = ht.id
INNER JOIN Team at ON m.away_team_id = at.id
WHERE m.league_id = 1  -- ID конкретной лиги
ORDER BY m.match_date DESC;

-- Найти чемпионаты с более чем 1 лигой
SELECT c.name, COUNT(l.id) AS league_count
FROM Championship c
LEFT JOIN League l ON c.id = l.championship_id
GROUP BY c.id
HAVING COUNT(l.id) > 1
ORDER BY league_count DESC;

-- Найти игроков, которые состоят в командах из лиг которые  называются кубок
SELECT p.name, t.name AS team_name
FROM Player p
JOIN PlayerTeam pt ON p.id = pt.player_id
JOIN Team t ON pt.team_id = t.id
WHERE EXISTS (
    SELECT 1 FROM League l
    WHERE l.id = t.league_id
    AND l.name LIKE '%Кубок%'  -- Пример: лиги с "Кубок" в названии
);

-- Ранжирование игроков по количеству команд, в которых они играли
SELECT p.name,
       COUNT(pt.team_id) AS teams_count,
       RANK() OVER (ORDER BY COUNT(pt.team_id) DESC) AS rank
FROM Player p
LEFT JOIN PlayerTeam pt ON p.id = pt.player_id
GROUP BY p.id
ORDER BY teams_count DESC
LIMIT 52;

-- Найти игроков, участвующих в конкретном чемпионате (по имени)
SELECT p.name, c.name AS championship
FROM Player p
JOIN PlayerTeam pt ON p.id = pt.player_id
JOIN Championship c ON pt.championship_id = c.id
WHERE pt.championship_id = ANY(
    SELECT id FROM Championship WHERE name LIKE '%Кубок первого курса%'
);

-- Получить все лиги с информацией о количестве матчей
SELECT
    l.name AS league_name,
    c.name AS championship,
    COUNT(m.id) AS matches_count,
    CASE
        WHEN COUNT(m.id) = 0 THEN NULL
        ELSE MAX(m.match_date)
    END AS last_match,
    CASE
        WHEN COUNT(m.id) = 0 THEN 'Нет матчей'
        ELSE TO_CHAR(MAX(m.match_date), 'DD.MM.YYYY HH24:MI')
    END AS last_match_text
FROM League l
JOIN Championship c ON l.championship_id = c.id
LEFT JOIN Match m ON l.id = m.league_id
GROUP BY l.id, c.name
ORDER BY matches_count DESC;

-- Для каждой команды показать последние 3 матча
WITH team_matches AS (
    SELECT t.id, t.name AS team_name,
           m.match_date,
           LEAD(m.match_date, 1) OVER (PARTITION BY t.id ORDER BY m.match_date DESC) AS next_match,
           LAG(m.match_date, 1) OVER (PARTITION BY t.id ORDER BY m.match_date DESC) AS prev_match,
           ROW_NUMBER() OVER (PARTITION BY t.id ORDER BY m.match_date DESC) AS match_num
    FROM Team t
    JOIN Match m ON t.id = m.home_team_id OR t.id = m.away_team_id
)
SELECT team_name, match_date, next_match, prev_match
FROM team_matches
WHERE match_num <= 3
ORDER BY team_name, match_date DESC;

-- Найти игроков, у которых больше команд, чем у всех игроков младше 25 лет
SELECT p.name, COUNT(pt.team_id) AS teams_count
FROM Player p
JOIN PlayerTeam pt ON p.id = pt.player_id
WHERE EXTRACT(YEAR FROM AGE(p.created_at)) < 25  -- Пример: игроки "моложе" 25 лет
GROUP BY p.id
HAVING COUNT(pt.team_id) > ALL (
    SELECT AVG(team_count)
    FROM (
        SELECT COUNT(pt2.team_id) AS team_count
        FROM Player p2
        JOIN PlayerTeam pt2 ON p2.id = pt2.player_id
        GROUP BY p2.id
    ) AS avg_counts
);

-- Получить статистику по чемпионатам: количество лиг, команд, игроков и матчей
SELECT
    c.name AS championship,
    (SELECT COUNT(*) FROM League WHERE championship_id = c.id) AS leagues_count,
    (SELECT COUNT(*) FROM Team t JOIN League l ON t.league_id = l.id WHERE l.championship_id = c.id) AS teams_count,
    (SELECT COUNT(DISTINCT pt.player_id)
     FROM PlayerTeam pt
     JOIN Team t ON pt.team_id = t.id
     JOIN League l ON t.league_id = l.id
     WHERE l.championship_id = c.id) AS players_count,
    (SELECT COUNT(*)
     FROM Match m
     JOIN League l ON m.league_id = l.id
     WHERE l.championship_id = c.id) AS matches_count,
    (SELECT MAX(match_date)
     FROM Match m
     JOIN League l ON m.league_id = l.id
     WHERE l.championship_id = c.id) AS last_match_date
FROM Championship c
ORDER BY matches_count DESC
LIMIT 5 OFFSET 0;

-- Получить список команд с количеством игроков в указанном чемпионате
SELECT
    t.name AS team_name,
    l.name AS league_name,
    COUNT(pt.player_id) AS players_count
FROM Team t
JOIN League l ON t.league_id = l.id
LEFT JOIN PlayerTeam pt ON t.id = pt.team_id AND pt.championship_id = 1  -- ID нужного чемпионата
GROUP BY t.id, l.name
HAVING COUNT(pt.player_id) > 0  -- Только команды с игроками
ORDER BY players_count DESC;