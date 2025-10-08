-- BASIC QUERIES
-- Auto-extracted from full_script.sql on 2025-10-08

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

SELECT U.UserID, U.Username,
        SUM(ResourceSpent) / TIMESTAMPDIFF(DAY, MIN(UpgradeTime), NOW()) AS ResourcePerDay
FROM UpgradeHistory UH
JOIN User U ON UH.UserID = U.UserID
GROUP BY U.UserID
ORDER BY ResourcePerDay DESC;
