-- SCHEMA DDL
-- Auto-extracted from full_script.sql on 2025-10-08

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

CREATE TABLE TownHall (
    UserID INT PRIMARY KEY,
    Level INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID)
);

CREATE TABLE UpgradeHistory (
    UpgradeID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT,
    ResourceSpent INT,
    UpgradeTime DATETIME,
    FOREIGN KEY (UserID) REFERENCES User(UserID)
);
