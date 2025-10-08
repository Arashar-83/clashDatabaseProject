-- ANALYTICS QUERIES (CTEs, windows, reports)
-- Auto-extracted from full_script.sql on 2025-10-08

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
