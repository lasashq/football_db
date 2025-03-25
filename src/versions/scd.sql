CREATE TABLE database_version
(
    id          SERIAL PRIMARY KEY,
    version     VARCHAR(20)              NOT NULL,
    script_name VARCHAR(255)             NOT NULL,
    applied_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    checksum    VARCHAR(32)              NOT NULL,
    description TEXT
);

-- Игроки
CREATE TABLE Player
(
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(255)             NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Чемпионаты
CREATE TABLE Championship
(
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(255)             NOT NULL UNIQUE,
    field      VARCHAR(255)             NOT NULL,
    team_size  INTEGER                  NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Лиги
CREATE TABLE League
(
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(255)             NOT NULL,
    championship_id INTEGER                  NOT NULL,
    created_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (championship_id) REFERENCES Championship (id) ON DELETE CASCADE,
    UNIQUE (name, championship_id)
);

--команды
CREATE TABLE Team
(
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(255)             NOT NULL,
    league_id  INTEGER                  NOT NULL,
    points     INTEGER                           DEFAULT 0,
    scored     INTEGER                           DEFAULT 0,
    missed     INTEGER                           DEFAULT 0,
    balance    INTEGER GENERATED ALWAYS AS (scored - missed) STORED,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (league_id) REFERENCES League (id) ON DELETE CASCADE
);

-- Игры
CREATE TABLE Match
(
    id             SERIAL PRIMARY KEY,
    league_id      INTEGER                  NOT NULL,
    home_team_id   INTEGER                  NOT NULL,
    away_team_id   INTEGER                  NOT NULL,
    scheduled_date TIMESTAMP WITH TIME ZONE NOT NULL,
    score          VARCHAR(10)                       DEFAULT '0:0',
    status         VARCHAR(20)                       DEFAULT 'scheduled',
    created_at     TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (league_id) REFERENCES League (id) ON DELETE CASCADE,
    FOREIGN KEY (home_team_id) REFERENCES Team (id) ON DELETE CASCADE,
    FOREIGN KEY (away_team_id) REFERENCES Team (id) ON DELETE CASCADE,
    CHECK (home_team_id <> away_team_id),
    CHECK (score ~ '^\d+:\d+$')
);

--
CREATE TABLE PlayerTeam
(
    id              SERIAL PRIMARY KEY,
    player_id       INTEGER                  NOT NULL,
    team_id         INTEGER                  NOT NULL,
    championship_id INTEGER                  NOT NULL,
    games           INTEGER                           DEFAULT 0,
    goals           INTEGER                           DEFAULT 0,
    assists         INTEGER                           DEFAULT 0,
    created_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (player_id) REFERENCES Player (id) ON DELETE CASCADE,
    FOREIGN KEY (team_id) REFERENCES Team (id) ON DELETE CASCADE,
    FOREIGN KEY (championship_id) REFERENCES Championship (id) ON DELETE CASCADE,
    UNIQUE (player_id, team_id, championship_id)
);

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

INSERT INTO database_version (version, script_name, checksum, description)
VALUES ('1.0.0', 'initial_scheme.sql',
        MD5('4f7ee53e5afdfa101e585f9dae4a33ae'),
        'Initial database schema');