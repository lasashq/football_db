# База данных для сайта про футбольные мероприятия МФТИ

## Основные сущности

### Player

Личная карточка игрока, содержит его ФИО

### Champoinship

Чемпионат (первенство). У разных чемпионатов могут отличаться правила. 

### League

Лига. Относится к какому-то чемпионату. 

### Team

Команда. Относится к конкретной лиге (не запрещено заявлять команду в несколько чемпионатов, для каждой лиги отдельная карточка)

### PlayerTeam 

Сущность, связывающая игрока и команду

### Match

Матч. Относится к лиге, происходит между двумя командами. 

## Логическая модель

![conceptual_diagram.png](logic_model/conceptual_diagram.png)

![logical_scheme.png](logic_model/logical_scheme.png)

## Типовые запросы: 

### Получение всех матчей лиги с именами команд

```postgresql
SELECT m.id, m.match_date,
       ht.name AS home_team, at.name AS away_team
FROM Match m
INNER JOIN Team ht ON m.home_team_id = ht.id
INNER JOIN Team at ON m.away_team_id = at.id
WHERE m.league_id = 1  -- ID конкретной лиги
ORDER BY m.match_date DESC;
```

### Найти игроков, которые играют в Кубке первого курса
```postgresql
SELECT p.name, c.name AS championship
FROM Player p
JOIN PlayerTeam pt ON p.id = pt.player_id
JOIN Championship c ON pt.championship_id = c.id
WHERE pt.championship_id = ANY(
    SELECT id FROM Championship WHERE name LIKE '%Кубок первого курса%'
);
```