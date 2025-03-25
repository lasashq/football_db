-- Игроки
CREATE TABLE Player (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Чемпионаты (с уникальным именем)
CREATE TABLE Championship (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,  -- Добавлено UNIQUE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Лиги (каждая принадлежит ровно одному чемпионату, имя уникально в рамках чемпионата)
CREATE TABLE League (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    championship_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (championship_id) REFERENCES Championship(id) ON DELETE CASCADE,
    UNIQUE (name, championship_id)  -- Комбинация имени и чемпионата уникальна
);

-- Команды (каждая принадлежит ровно одной лиге)
CREATE TABLE Team (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    league_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (league_id) REFERENCES League(id) ON DELETE CASCADE
);

-- Матчи (каждый принадлежит лиге, имеет хозяев и гостей)
CREATE TABLE Match (
    id SERIAL PRIMARY KEY,
    league_id INTEGER NOT NULL,
    home_team_id INTEGER NOT NULL,
    away_team_id INTEGER NOT NULL,
    match_date TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (league_id) REFERENCES League(id) ON DELETE CASCADE,
    FOREIGN KEY (home_team_id) REFERENCES Team(id) ON DELETE CASCADE,
    FOREIGN KEY (away_team_id) REFERENCES Team(id) ON DELETE CASCADE,
    CHECK (home_team_id <> away_team_id)
);

-- Связь игроков с командами в рамках чемпионатов
CREATE TABLE PlayerTeam (
    id SERIAL PRIMARY KEY,
    player_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    championship_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (player_id) REFERENCES Player(id) ON DELETE CASCADE,
    FOREIGN KEY (team_id) REFERENCES Team(id) ON DELETE CASCADE,
    FOREIGN KEY (championship_id) REFERENCES Championship(id) ON DELETE CASCADE,
    UNIQUE (player_id, team_id, championship_id)
);

-- Создаем индексы
CREATE INDEX idx_league_championship ON League(championship_id);
CREATE INDEX idx_team_league ON Team(league_id);
CREATE INDEX idx_match_league ON Match(league_id);
CREATE INDEX idx_match_teams ON Match(home_team_id, away_team_id);
CREATE INDEX idx_playerteam_player ON PlayerTeam(player_id);
CREATE INDEX idx_playerteam_team ON PlayerTeam(team_id);
CREATE INDEX idx_playerteam_championship ON PlayerTeam(championship_id);

-- Триггер для проверки, что команда принадлежит указанному чемпионату
/*CREATE OR REPLACE FUNCTION check_team_championship()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Team t
        JOIN League l ON t.league_id = l.id
        WHERE t.id = NEW.team_id AND l.championship_id = NEW.championship_id
    ) THEN
        RAISE EXCEPTION 'Команда % не принадлежит чемпионату %', NEW.team_id, NEW.championship_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_playerteam_championship_check
BEFORE INSERT OR UPDATE ON PlayerTeam
FOR EACH ROW EXECUTE FUNCTION check_team_championship(); */

-- Триггер для проверки, что команды матча принадлежат той же лиге
/*CREATE OR REPLACE FUNCTION check_match_teams_league()
RETURNS TRIGGER AS $$
BEGIN
    -- Проверяем home_team
    IF NOT EXISTS (
        SELECT 1 FROM Team
        WHERE id = NEW.home_team_id AND league_id = NEW.league_id
    ) THEN
        RAISE EXCEPTION 'Домашняя команда % не принадлежит лиге %', NEW.home_team_id, NEW.league_id;
    END IF;

    -- Проверяем away_team
    IF NOT EXISTS (
        SELECT 1 FROM Team
        WHERE id = NEW.away_team_id AND league_id = NEW.league_id
    ) THEN
        RAISE EXCEPTION 'Гостевая команда % не принадлежит лиге %', NEW.away_team_id, NEW.league_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_match_teams_league_check
BEFORE INSERT OR UPDATE ON Match
FOR EACH ROW EXECUTE FUNCTION check_match_teams_league();*/