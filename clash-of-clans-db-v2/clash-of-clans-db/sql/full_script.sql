drop database clashdb;
create database if not exists clashdb;
use clashdb;
CREATE TABLE User (
    UserID INT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Level INT CHECK (Level >= 1),
    Gold INT CHECK (Gold >= 0),
    Elixir INT CHECK (Elixir >= 0),
    DarkElixir INT CHECK (DarkElixir >= 0),
    Trophy INT CHECK (Trophy >= 0)
);
CREATE TABLE Building (
    BuildingID INT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    UpgradeCost VARCHAR(100),
    Width INT CHECK (Width > 0),
    Height INT CHECK (Height > 0),
    Level INT CHECK (Level >= 1),
    Type ENUM('Defensive', 'Production', 'Storage') NOT NULL
);
INSERT INTO Building (BuildingID, Name, UpgradeCost, Width, Height, Level, Type)
SELECT
    n + 1000 AS BuildingID,
    CONCAT('Building_', n),
    CONCAT('Gold:', FLOOR(RAND() * 1000000)),
    FLOOR(RAND() * 4) + 2,    -- Width between 2 and 5
    FLOOR(RAND() * 4) + 2,    -- Height between 2 and 5
    FLOOR(RAND() * 15) + 1,  -- Level between 1 and 15
    ELT(1 + FLOOR(RAND() * 3), 'Defensive', 'Production', 'Storage')
FROM (
    SELECT @row_b := @row_b + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT @row_b := 0) r
) t
ON DUPLICATE KEY UPDATE Name = VALUES(Name);

CREATE TABLE UserBuilding (
    UserBuildingID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    BuildingID INT NOT NULL,
    XCoordinate INT CHECK (XCoordinate >= 0),
    YCoordinate INT CHECK (YCoordinate >= 0),
    FOREIGN KEY (UserID) REFERENCES User(UserID),
    FOREIGN KEY (BuildingID) REFERENCES Building(BuildingID)
);
CREATE TABLE Troop (
    TroopID INT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    HitPoint INT CHECK (HitPoint > 0),
    Damage INT CHECK (Damage > 0),
    DamageType ENUM('GroundToGround', 'GroundToAir', 'AirToBoth'),
    Capacity INT CHECK (Capacity > 0)
);
INSERT INTO Troop (TroopID, Name, HitPoint, Damage, DamageType, Capacity)
SELECT
    n AS TroopID,
    CONCAT('Troop_', n),
    FLOOR(RAND() * 500) + 50, -- HitPoint between 50 and 550
    FLOOR(RAND() * 100) + 10, -- Damage between 10 and 110
    ELT(1 + FLOOR(RAND() * 3), 'GroundToGround', 'GroundToAir', 'AirToBoth'),
    FLOOR(RAND() * 10) + 1    -- Capacity between 1 and 11
FROM (
    SELECT @row_t := @row_t + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT @row_t := 0) r
) t

ON DUPLICATE KEY UPDATE Name = VALUES(Name);
CREATE TABLE UserTroop (
    UserID INT,
    TroopID INT,
    Level INT CHECK (Level >= 1),
    PRIMARY KEY (UserID, TroopID),
    FOREIGN KEY (UserID) REFERENCES User(UserID),
    FOREIGN KEY (TroopID) REFERENCES Troop(TroopID)
);

CREATE TABLE Attack (
    AttackID INT PRIMARY KEY AUTO_INCREMENT,
    UserID_Offender INT NOT NULL,
    UserID_Defender INT NOT NULL,
    Castle_Destroyed FLOAT CHECK (Castle_Destroyed BETWEEN 0 AND 100),
    Stars_achieved INT CHECK (Stars_achieved BETWEEN 0 AND 3),
    Attack_Time DATETIME,
    FOREIGN KEY (UserID_Offender) REFERENCES User(UserID),
    FOREIGN KEY (UserID_Defender) REFERENCES User(UserID),
    CHECK (UserID_Offender <> UserID_Defender)
);
ALTER TABLE Attack ADD COLUMN Attack_Duration INT;
SELECT T.TroopID, T.Name, T.HitPoint, T.Damage, T.DamageType, T.Capacity, UT.Level
FROM Troop T
JOIN UserTroop UT ON T.TroopID = UT.TroopID
WHERE UT.UserID = 1;

SELECT UB.UserBuildingID, B.Name, B.Level, UB.XCoordinate, UB.YCoordinate
FROM UserBuilding UB
JOIN Building B ON UB.BuildingID = B.BuildingID
WHERE UB.UserID = 1 AND B.Level > 5;

SELECT UserID, Username, Gold, Elixir, DarkElixir
FROM User;

SELECT UB.XCoordinate, UB.YCoordinate, U.Username
FROM UserBuilding UB
JOIN Building B ON UB.BuildingID = B.BuildingID
JOIN User U ON UB.UserID = U.UserID
WHERE B.Name = 'Archer Tower';

SELECT Name
FROM Troop
WHERE DamageType = 'AirToBoth';

SELECT UB.UserBuildingID, B.Name, UB.XCoordinate, UB.YCoordinate
FROM UserBuilding UB
JOIN Building B ON UB.BuildingID = B.BuildingID
JOIN User U ON UB.UserID = U.UserID
WHERE U.Username = 'warlord' AND B.Name = 'Barracks';

SELECT BuildingID, Name, Width, Height
FROM Building
WHERE Width > 4 OR Height > 4;

INSERT INTO User (UserID, Username, Level, Gold, Elixir, DarkElixir, Trophy)
SELECT
    t.n AS UserID,
    CONCAT('Player', t.n),
    FLOOR(RAND() * 15) + 1,
    FLOOR(RAND() * 50000),
    FLOOR(RAND() * 40000),
    FLOOR(RAND() * 10000),
    FLOOR(RAND() * 6000)
FROM (
    SELECT @row := @row + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) c,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) d,
    (SELECT @row := 0) r
) t
LIMIT 10000;

INSERT INTO UserTroop (UserID, TroopID, Level)
SELECT
    U.UserID,
    T.TroopID,
    FLOOR(RAND() * 10) + 1 -- Level between 1 and 10
FROM
    User U
JOIN
    (SELECT n FROM (
        SELECT @row_ut := @row_ut + 1 AS n FROM
        (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
        (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
        (SELECT @row_ut := 0) r
    ) t WHERE n < 5) as random_ids ON 1=1 -- برای ایجاد 5 ردیف UserTroop برای هر User
JOIN
    Troop T ON T.TroopID = FLOOR(1 + RAND() * (SELECT MAX(TroopID) FROM Troop))
ON DUPLICATE KEY UPDATE Level = VALUES(Level); -- Added this line to handle duplicates

INSERT INTO UserBuilding (UserID, BuildingID, XCoordinate, YCoordinate)
SELECT
    (SELECT UserID FROM User ORDER BY RAND() LIMIT 1),
    (SELECT BuildingID FROM Building ORDER BY RAND() LIMIT 1),
    FLOOR(RAND() * 50), -- XCoordinate
    FLOOR(RAND() * 50)  -- YCoordinate
FROM (
    SELECT @row_ub := @row_ub + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) c,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) d,
    (SELECT @row_ub := 0) r
) t
WHERE t.n <= 10000;

CREATE TABLE AttackTroopUsage (
    AttackID INT,
    TroopID INT,
    Count INT,
    PRIMARY KEY (AttackID, TroopID),
    FOREIGN KEY (AttackID) REFERENCES Attack(AttackID),
    FOREIGN KEY (TroopID) REFERENCES Troop(TroopID)
);

CREATE TABLE AttackDestroyedBuildings (
    AttackID INT,
    UserBuildingID INT,
    DestroyedPercent FLOAT,
    PRIMARY KEY (AttackID, UserBuildingID),
    FOREIGN KEY (AttackID) REFERENCES Attack(AttackID),
    FOREIGN KEY (UserBuildingID) REFERENCES UserBuilding(UserBuildingID)
);

CREATE TABLE Wall (
    WallID INT PRIMARY KEY,
    UserID INT,
    Level INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID)
);
INSERT INTO Wall (WallID, UserID, Level)
SELECT
    n AS WallID,
    (SELECT UserID FROM User ORDER BY RAND() LIMIT 1),
    FLOOR(RAND() * 15) + 1 -- Level between 1 and 15
FROM (
    SELECT @row_w := @row_w + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) c,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) d,
    (SELECT @row_w := 0) r
) t
WHERE t.n <= 10000;
CREATE TABLE TownHall (
    UserID INT PRIMARY KEY,
    Level INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID)
);
INSERT INTO TownHall (UserID, Level)
SELECT
    UserID,
    FLOOR(RAND() * 15) + 1 -- Level between 1 and 15
FROM User
ON DUPLICATE KEY UPDATE Level = VALUES(Level);
INSERT INTO Attack (UserID_Offender, UserID_Defender, Castle_Destroyed, Stars_achieved, Attack_Time, Attack_Duration)
SELECT
    @offender_id := (SELECT UserID FROM User ORDER BY RAND() LIMIT 1),
    (SELECT UserID FROM User WHERE UserID <> @offender_id ORDER BY RAND() LIMIT 1),
    ROUND(RAND() * 100, 2), -- Castle_Destroyed between 0 and 100
    FLOOR(RAND() * 4),       -- Stars_achieved between 0 and 3
    FROM_UNIXTIME(UNIX_TIMESTAMP('2023-01-01 00:00:00') + FLOOR(RAND() * (UNIX_TIMESTAMP(NOW()) - UNIX_TIMESTAMP('2023-01-01 00:00:00')))), -- Random date
    FLOOR(RAND() * 240) + 30
FROM (
    SELECT @row_a := @row_a + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) c,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) d,
    (SELECT @row_a := 0) r
) t
WHERE t.n <= 10000;
INSERT INTO AttackTroopUsage (AttackID, TroopID, Count)
SELECT
    (SELECT AttackID FROM Attack ORDER BY RAND() LIMIT 1),
    (SELECT TroopID FROM Troop ORDER BY RAND() LIMIT 1),
    FLOOR(RAND() * 100) + 1 -- Count between 1 and 100
FROM (
    SELECT @row_atu := @row_atu + 1 AS n FROM
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) a,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) b,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) c,
    (SELECT 0 UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) d,
    (SELECT @row_atu := 0) r
) t
WHERE t.n <= 10000
ON DUPLICATE KEY UPDATE Count = VALUES(Count);
WITH SuccessfulUsers AS (
    SELECT DISTINCT A.UserID_Offender
    FROM Attack A
    JOIN User U ON A.UserID_Offender = U.UserID
    WHERE A.Stars_achieved >= 2
      AND ABS(U.Level - (SELECT Level FROM User WHERE UserID = 1)) <= 2
)

SELECT T.Name, SUM(ATU.Count) AS TotalUsed
FROM SuccessfulUsers SU
JOIN Attack A ON SU.UserID_Offender = A.UserID_Offender
JOIN AttackTroopUsage ATU ON A.AttackID = ATU.AttackID
JOIN Troop T ON ATU.TroopID = T.TroopID
GROUP BY T.Name
ORDER BY TotalUsed DESC
LIMIT 10;-- mahdod taa 10 taa

WITH AvgTrophyPerLevel AS (
    SELECT Level, AVG(Trophy) AS AvgTrophy
    FROM User
    GROUP BY Level
)

SELECT U.Username, U.Level, U.Trophy, A.AvgTrophy,
        CASE
          WHEN U.Trophy > 1.2 * A.AvgTrophy THEN 'high'
          WHEN U.Trophy < 0.8 * A.AvgTrophy THEN 'low'
          ELSE 'mid'
        END AS TrophyStatus
FROM User U
JOIN AvgTrophyPerLevel A ON U.Level = A.Level
WHERE U.UserID = 3;-- inja farz kardim userid 3 hast vali mishe avaz kard

 CREATE TABLE UpgradeHistory (
    UpgradeID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT,
    ResourceSpent INT,
    UpgradeTime DATETIME,
    FOREIGN KEY (UserID) REFERENCES User(UserID)
);

SELECT U.UserID, U.Username,
        SUM(ResourceSpent) / TIMESTAMPDIFF(DAY, MIN(UpgradeTime), NOW()) AS ResourcePerDay
FROM UpgradeHistory UH
JOIN User U ON UH.UserID = U.UserID
GROUP BY U.UserID
ORDER BY ResourcePerDay DESC;

INSERT INTO AttackDestroyedBuildings(AttackID, UserBuildingID, DestroyedPercent)
SELECT
    (SELECT AttackID FROM Attack ORDER BY RAND() LIMIT 1),
    (SELECT UserBuildingID FROM UserBuilding ORDER BY RAND() LIMIT 1),
    ROUND(RAND() * 100, 2)
FROM
    (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) AS A,
    (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) AS B,
    (SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) AS C
LIMIT 10000
ON DUPLICATE KEY UPDATE DestroyedPercent = VALUES(DestroyedPercent); -- Added this line to handle duplicates

WITH Total AS (
    SELECT U.Level, COUNT(*) AS TotalCount
    FROM Attack A
    JOIN User U ON A.UserID_Offender = U.UserID
    GROUP BY U.Level
),
Quick AS (
    SELECT U.Level, COUNT(*) AS QuickCount
    FROM Attack A
    JOIN User U ON A.UserID_Offender = U.UserID
    WHERE A.Attack_Duration < 60
    GROUP BY U.Level
)

SELECT T.Level,
        IFNULL(Q.QuickCount, 0) AS QuickCount,
        T.TotalCount,
        (IFNULL(Q.QuickCount, 0) / T.TotalCount) * 100 AS QuickPercentage
FROM Total T
LEFT JOIN Quick Q ON T.Level = Q.Level;

WITH SuccessfulDefense AS (
    SELECT DISTINCT UserID_Defender AS UserID
    FROM Attack
    WHERE Stars_achieved < 1
)

SELECT U.Username,
        AVG(W.Level) AS AvgWallLevel,
        TH.Level AS TownHallLevel,
        (AVG(W.Level) - TH.Level) AS Difference
FROM SuccessfulDefense SD
JOIN User U ON SD.UserID = U.UserID
JOIN Wall W ON U.UserID = W.UserID
JOIN TownHall TH ON U.UserID = TH.UserID
GROUP BY U.UserID;

WITH TroopEffect AS (
    SELECT A.UserID_Offender, T.Name, SUM(ATU.Count * T.Damage) AS TotalDamage
    FROM Attack A
    JOIN AttackTroopUsage ATU ON A.AttackID = ATU.AttackID
    JOIN Troop T ON ATU.TroopID = T.TroopID
    GROUP BY A.UserID_Offender, T.TroopID
)

SELECT UserID_Offender, Name, TotalDamage
FROM (
    SELECT *, RANK() OVER (PARTITION BY UserID_Offender ORDER BY TotalDamage DESC) AS rnk
    FROM TroopEffect
) X
WHERE rnk = 1;