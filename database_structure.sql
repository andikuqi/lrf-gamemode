-- Last Ride Freeroam database structure. No player data.
/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
DROP TABLE IF EXISTS `BadSports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `BadSports` (
  `BSP_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(24) DEFAULT NULL,
  `IP` varchar(16) DEFAULT NULL,
  `Admin` varchar(24) DEFAULT NULL,
  `Reason` varchar(50) DEFAULT NULL,
  `Date` int(11) DEFAULT NULL,
  `Days` int(11) DEFAULT NULL,
  PRIMARY KEY (`BSP_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `BlackListedIPs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `BlackListedIPs` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `ip` varchar(24) NOT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ChallengeStats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ChallengeStats` (
  `Name` varchar(25) NOT NULL DEFAULT 'NoName',
  `HayclimbChallenge` int(5) NOT NULL,
  `ParkourChallenge` int(5) NOT NULL,
  `MonsterChallenge` int(5) NOT NULL,
  `QuadChallenge` int(5) NOT NULL,
  `Bike1Challenge` int(5) NOT NULL,
  `Skydive1Challenge` int(5) NOT NULL,
  `Skydive2Challenge` int(5) NOT NULL,
  `BMXChallenge` int(5) NOT NULL,
  `Skydive3Challenge` int(5) NOT NULL,
  `MultiPChallenge` int(5) NOT NULL,
  `BP1Challenge` int(5) NOT NULL,
  `BP2Challenge` int(5) NOT NULL,
  `BP3Challenge` int(5) NOT NULL,
  `BP4Challenge` int(5) NOT NULL,
  `Parkour2Challenge` int(5) NOT NULL,
  `BC2Challenge` int(5) NOT NULL,
  `Parkour3Challenge` int(5) NOT NULL,
  `Skydive4Challenge` int(5) NOT NULL,
  `Hayclimb2Challenge` int(5) NOT NULL,
  `Hayclimb3Challenge` int(5) NOT NULL,
  `BP5Challenge` int(5) NOT NULL,
  `BP6Challenge` int(5) NOT NULL,
  `BP7Challenge` int(5) NOT NULL,
  `Hayclimb4Challenge` int(5) NOT NULL,
  `Quad2Challenge` int(5) NOT NULL,
  `BP8Challenge` int(5) NOT NULL,
  `Hayclimb5Challenge` int(5) NOT NULL,
  `Hayclimb6Challenge` int(5) NOT NULL,
  `Hayclimb7Challenge` int(5) NOT NULL,
  `SanchezChallenge` int(5) NOT NULL,
  `Sanchez2Challenge` int(5) NOT NULL,
  `BC3Challenge` int(5) NOT NULL,
  `Parkour4Challenge` int(5) NOT NULL,
  `Skydive5Challenge` int(5) NOT NULL,
  `Parkour5Challenge` int(5) NOT NULL,
  `Skydive6Challenge` int(5) NOT NULL,
  `Parkour6Challenge` int(5) NOT NULL,
  `Parkour7Challenge` int(5) NOT NULL,
  `BP9Challenge` int(5) NOT NULL,
  `BC4Challenge` int(5) NOT NULL,
  `Parkour8Challenge` int(5) NOT NULL,
  `BP10Challenge` int(5) NOT NULL,
  `Quad3Challenge` int(5) NOT NULL,
  `Hayclimb8Challenge` int(5) NOT NULL,
  `Sanchez3Challenge` int(5) NOT NULL,
  `Skydive7Challenge` int(5) NOT NULL,
  `MC2Challenge` int(5) NOT NULL,
  `BC5Challenge` int(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `CommandsBlock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `CommandsBlock` (
  `Name` varchar(24) DEFAULT NULL,
  `Admin` varchar(24) DEFAULT NULL,
  `Reason` varchar(60) DEFAULT NULL,
  `Time` int(11) DEFAULT NULL,
  `Date` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `UpdateAdminCheck`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `UpdateAdminCheck` (
  `LastTime` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `achievements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `achievements` (
  `ID` int(7) unsigned NOT NULL AUTO_INCREMENT,
  `reg_id` mediumint(7) unsigned NOT NULL,
  `name` varchar(24) CHARACTER SET utf8mb3 COLLATE utf8mb3_uca1400_ai_ci NOT NULL,
  `a1` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Grim Reaper',
  `a2` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Mass Killer',
  `a3` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'You''re Rich',
  `a4` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Official Stunter',
  `a5` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a6` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a7` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a8` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a9` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a10` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a11` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a12` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a13` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a14` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a15` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a16` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a17` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a18` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a19` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a20` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a21` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `a22` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Human Calculator',
  `a23` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Derby Pro',
  `a24` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Pro Cop',
  `a25` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Pro Theif',
  `a26` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Pickpocketer',
  `a27` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Ruthless',
  `a28` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'CookieJar Hunter',
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Player Achivements';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity` (
  `reg_id` mediumint(7) unsigned NOT NULL DEFAULT 0,
  `name` varchar(21) NOT NULL,
  `IP` varchar(16) NOT NULL,
  `jointime` int(11) unsigned NOT NULL,
  `leavetime` int(11) unsigned NOT NULL DEFAULT 0,
  KEY `reg_id` (`reg_id`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Activity Log';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `admin_queue`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_queue` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `action` varchar(16) NOT NULL,
  `target` varchar(32) NOT NULL,
  `minutes` int(11) NOT NULL DEFAULT 0,
  `reason` varchar(128) NOT NULL DEFAULT '',
  `by_name` varchar(64) NOT NULL DEFAULT '',
  `by_discord` varchar(32) NOT NULL DEFAULT '',
  `status` varchar(16) NOT NULL DEFAULT 'pending',
  `result` varchar(160) NOT NULL DEFAULT '',
  `created` timestamp NULL DEFAULT current_timestamp(),
  `done_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `adminlog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `adminlog` (
  `command` varchar(14) NOT NULL,
  `admin` varchar(21) NOT NULL,
  `adminid` mediumint(7) unsigned NOT NULL,
  `player` varchar(21) NOT NULL DEFAULT '*',
  `playerid` mediumint(7) NOT NULL DEFAULT -1,
  `str` varchar(128) NOT NULL DEFAULT '*',
  `time` int(11) unsigned NOT NULL,
  KEY `adminid` (`adminid`),
  KEY `playerid` (`playerid`),
  KEY `time` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `animations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `animations` (
  `anim_id` int(11) NOT NULL,
  `lib` varchar(32) NOT NULL,
  `name` varchar(48) NOT NULL,
  `descr` varchar(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`anim_id`),
  KEY `lib` (`lib`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `bans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bans` (
  `BanID` smallint(5) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Ban ID',
  `user_banned` varchar(24) NOT NULL COMMENT 'Banned Player Name',
  `bIP` varchar(16) NOT NULL COMMENT 'Banned Player IP',
  `user_banner` varchar(24) NOT NULL DEFAULT '*' COMMENT 'Admin Name',
  `ban_reason` varchar(60) NOT NULL DEFAULT '*' COMMENT 'Ban Reason',
  `ban_timestamp` int(11) unsigned NOT NULL COMMENT 'Ban Date',
  `ban_time` int(11) unsigned NOT NULL COMMENT 'Ban Time (0 = Permenant)',
  `ban_minigame` varchar(32) NOT NULL DEFAULT 'Freeroam',
  PRIMARY KEY (`BanID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=COMPACT;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `build_deleted`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `build_deleted` (
  `bp_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rx` float NOT NULL DEFAULT 0,
  `ry` float NOT NULL DEFAULT 0,
  `rz` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `created` int(11) NOT NULL DEFAULT 0,
  `house_id` int(11) NOT NULL DEFAULT 0,
  `deleted_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`bp_id`),
  KEY `ridx` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `build_editors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `build_editors` (
  `owner_reg` int(11) NOT NULL,
  `editor_reg` int(11) NOT NULL,
  `added_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`owner_reg`,`editor_reg`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `build_objects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `build_objects` (
  `model` int(11) NOT NULL,
  `name` varchar(48) NOT NULL,
  `category` varchar(40) NOT NULL,
  PRIMARY KEY (`model`),
  KEY `cidx` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `build_placed`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `build_placed` (
  `bp_id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `rx` float NOT NULL DEFAULT 0,
  `ry` float NOT NULL DEFAULT 0,
  `rz` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `created` int(11) NOT NULL DEFAULT 0,
  `house_id` int(11) NOT NULL DEFAULT 0,
  `colour` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`bp_id`),
  KEY `ridx` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cbugtimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cbugtimes` (
  `regid` int(11) NOT NULL,
  `ms` float NOT NULL,
  `time` int(11) NOT NULL,
  `holder` varchar(24) NOT NULL,
  PRIMARY KEY (`regid`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `comments` (
  `Name` text DEFAULT NULL,
  `Comment` text DEFAULT NULL,
  `Timestamp` text DEFAULT NULL,
  `CKey` text DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cooldowns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cooldowns` (
  `reg_id` int(11) NOT NULL,
  `name` varchar(24) NOT NULL,
  `ip` varchar(16) NOT NULL DEFAULT '',
  `admin` varchar(24) NOT NULL,
  `reason` varchar(64) NOT NULL,
  `made_at` int(11) NOT NULL,
  `until_time` int(11) NOT NULL,
  PRIMARY KEY (`reg_id`),
  KEY `cd_ip` (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `discord_queue`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `discord_queue` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `channel` varchar(32) NOT NULL,
  `content` varchar(500) NOT NULL,
  `made_at` int(11) NOT NULL,
  `sent_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `unsent` (`sent_at`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `friend_reqs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `friend_reqs` (
  `from_reg` int(11) NOT NULL,
  `to_reg` int(11) NOT NULL,
  `made_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`from_reg`,`to_reg`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `friends`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `friends` (
  `reg_id` int(11) NOT NULL,
  `friend_reg` int(11) NOT NULL,
  `since` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`reg_id`,`friend_reg`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `group_ranks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `group_ranks` (
  `rank_id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `name` varchar(48) NOT NULL,
  PRIMARY KEY (`rank_id`),
  KEY `gidx` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `groups` (
  `gID` mediumint(6) NOT NULL AUTO_INCREMENT,
  `gName` varchar(512) NOT NULL,
  `gTag` varchar(128) DEFAULT NULL,
  `gFounder` varchar(24) NOT NULL COMMENT 'Group Founder',
  `gScore` int(8) NOT NULL DEFAULT 0,
  `gDate` int(11) NOT NULL DEFAULT 0,
  `gColor` int(11) NOT NULL DEFAULT -1,
  `rank_1` varchar(26) NOT NULL DEFAULT 'New Member',
  `rank_2` varchar(26) NOT NULL DEFAULT 'Member',
  `rank_3` varchar(26) NOT NULL DEFAULT 'Senior Member',
  `rank_4` varchar(26) NOT NULL DEFAULT 'Advisor',
  `rank_5` varchar(26) NOT NULL DEFAULT 'Co-Leader',
  `rank_6` varchar(26) NOT NULL DEFAULT 'Leader',
  `gChest` bigint(20) NOT NULL DEFAULT 0,
  `gCapsDay` int(11) NOT NULL DEFAULT 0,
  `gCapsUsed` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`gID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `groupzones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `groupzones` (
  `zone_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL DEFAULT 0,
  `captured_at` int(11) NOT NULL DEFAULT 0,
  `protected_until` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`zone_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `house_builders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `house_builders` (
  `house_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `added_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`house_id`,`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `houses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `houses` (
  `house_id` mediumint(4) NOT NULL AUTO_INCREMENT,
  `hname` varchar(70) NOT NULL,
  `howner` varchar(21) NOT NULL,
  `hlocation` varchar(30) NOT NULL DEFAULT '*',
  `hpass` varchar(24) NOT NULL,
  `last_visited` int(11) unsigned NOT NULL DEFAULT 0,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `a` float NOT NULL DEFAULT 0,
  `cpx` float NOT NULL DEFAULT 0,
  `cpy` float NOT NULL DEFAULT 0,
  `cpz` float NOT NULL DEFAULT 0,
  `hvalue` int(12) unsigned NOT NULL DEFAULT 500,
  `hforsale` int(12) unsigned NOT NULL DEFAULT 0,
  `hstorage` int(12) unsigned NOT NULL DEFAULT 0,
  `hint` tinyint(2) unsigned NOT NULL DEFAULT 4,
  `hprivacy` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `hrenter` int(11) NOT NULL DEFAULT 0,
  `hrentexpire` int(11) NOT NULL DEFAULT 0,
  `hvip` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`house_id`),
  UNIQUE KEY `house_id` (`house_id`),
  KEY `hname` (`hname`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `interiors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `interiors` (
  `int_name` varchar(30) NOT NULL,
  `intx` float NOT NULL DEFAULT 0,
  `inty` float NOT NULL DEFAULT 0,
  `intz` float NOT NULL DEFAULT 0,
  `inta` float NOT NULL DEFAULT 0,
  `cpx` float NOT NULL DEFAULT 0,
  `cpy` float NOT NULL DEFAULT 0,
  `cpz` float NOT NULL DEFAULT 0,
  `interior` tinyint(2) unsigned NOT NULL DEFAULT 0,
  `value` int(12) unsigned NOT NULL DEFAULT 500,
  `intvip` tinyint(1) NOT NULL DEFAULT 0,
  `int_id` int(11) NOT NULL DEFAULT 0,
  `intblankmap` tinyint(1) NOT NULL DEFAULT 0,
  `inthidden` tinyint(1) NOT NULL DEFAULT 0,
  `doorx` float NOT NULL DEFAULT 0,
  `doory` float NOT NULL DEFAULT 0,
  `doorz` float NOT NULL DEFAULT 0,
  `destx` float NOT NULL DEFAULT 0,
  `desty` float NOT NULL DEFAULT 0,
  `destz` float NOT NULL DEFAULT 0,
  `destint` tinyint(2) NOT NULL DEFAULT 0,
  `intdoorhouse` int(11) NOT NULL DEFAULT 0,
  `inplace` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`int_name`),
  UNIQUE KEY `uk_int_id` (`int_id`),
  KEY `int_name` (`int_name`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `kicks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kicks` (
  `player` varchar(21) NOT NULL,
  `player_ip` varchar(16) NOT NULL,
  `player_regid` mediumint(7) unsigned NOT NULL,
  `admin` varchar(32) NOT NULL DEFAULT 'SYSTEM',
  `admin_regid` mediumint(7) unsigned NOT NULL DEFAULT 0,
  `reason` varchar(128) NOT NULL,
  `time` int(11) unsigned NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `labels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `labels` (
  `Text` varchar(250) DEFAULT NULL,
  `X` float DEFAULT NULL,
  `Y` float DEFAULT NULL,
  `Z` float DEFAULT NULL,
  `VW` int(11) DEFAULT NULL,
  `Reg` int(11) DEFAULT NULL,
  `Owner` varchar(25) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `materials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `materials` (
  `MatID` int(5) NOT NULL DEFAULT 0,
  `MatX` float NOT NULL DEFAULT 0,
  `MatY` float NOT NULL DEFAULT 0,
  `MatZ` float NOT NULL DEFAULT 0,
  `MatRX` float NOT NULL DEFAULT 0,
  `MatRY` float NOT NULL DEFAULT 0,
  `MatRZ` float NOT NULL DEFAULT 0,
  `MatText` varchar(25) NOT NULL DEFAULT '-1',
  `MatFont` varchar(50) NOT NULL DEFAULT 'Arial',
  `MatOwner` varchar(50) NOT NULL DEFAULT '-1',
  `MatColor` int(20) NOT NULL DEFAULT 0,
  `MatSize` int(5) NOT NULL DEFAULT 0,
  `MatBGC` int(5) NOT NULL DEFAULT 0,
  `MatALG` int(5) NOT NULL DEFAULT 0,
  `MatBold` int(5) NOT NULL DEFAULT 0,
  `MatRes` int(5) NOT NULL DEFAULT 0,
  `MatObjectID` int(5) NOT NULL DEFAULT 0,
  `MatIndex` int(5) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `mgbans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `mgbans` (
  `reg_id` int(11) NOT NULL,
  `minigame` varchar(32) NOT NULL,
  `until_time` int(11) NOT NULL DEFAULT 0,
  `banned_by` varchar(32) NOT NULL DEFAULT '',
  `reason` varchar(96) NOT NULL DEFAULT '',
  `made_at` int(11) NOT NULL DEFAULT 0,
  `banner_rank` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`reg_id`,`minigame`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `monthlycomp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `monthlycomp` (
  `test` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` int(11) NOT NULL,
  `name` varchar(30) NOT NULL,
  `hours` int(11) NOT NULL,
  `minutes` int(11) NOT NULL,
  `seconds` int(11) NOT NULL,
  `kills` int(11) NOT NULL,
  `deaths` int(11) NOT NULL,
  `score` int(11) NOT NULL,
  `rtests` int(11) NOT NULL,
  `mb_found` int(11) NOT NULL,
  `cookiejars` int(11) NOT NULL,
  `events_won` int(11) NOT NULL,
  `duels_won` int(11) NOT NULL,
  `races_won` int(11) NOT NULL,
  `fallouts` int(11) NOT NULL,
  `derby_wins` int(11) NOT NULL,
  PRIMARY KEY (`test`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `namechanges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `namechanges` (
  `num` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `reg_id` int(7) unsigned NOT NULL,
  `oldname` varchar(21) NOT NULL,
  `newname` varchar(21) NOT NULL,
  `time` int(11) unsigned NOT NULL,
  PRIMARY KEY (`num`),
  KEY `reg_id` (`reg_id`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `new_ban`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `new_ban` (
  `banid` int(11) NOT NULL COMMENT 'The ban index',
  `accountname` varchar(25) NOT NULL COMMENT 'the banned username',
  `admin` varchar(25) NOT NULL,
  `banip` varchar(18) NOT NULL,
  `unbantime` int(11) NOT NULL,
  `reason` varchar(40) NOT NULL,
  PRIMARY KEY (`banid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `panel_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `panel_settings` (
  `k` varchar(32) NOT NULL,
  `v` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `parkourtimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `parkourtimes` (
  `parkourid` smallint(3) NOT NULL AUTO_INCREMENT,
  `parkour` varchar(24) NOT NULL,
  `holder` varchar(24) NOT NULL DEFAULT 'NONE',
  `regid` bigint(10) NOT NULL DEFAULT -1,
  `ms` mediumint(7) NOT NULL DEFAULT 0,
  `time` int(12) NOT NULL,
  PRIMARY KEY (`parkourid`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `pcp_login_attempt`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pcp_login_attempt` (
  `la_id` int(11) NOT NULL AUTO_INCREMENT,
  `la_name` varchar(24) NOT NULL,
  `la_ip` varchar(45) DEFAULT NULL,
  `la_error` int(11) DEFAULT NULL,
  `la_time` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`la_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `pcp_page_perm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pcp_page_perm` (
  `pp_page` varchar(256) NOT NULL,
  `pp_perm` tinyint(1) NOT NULL DEFAULT -1,
  PRIMARY KEY (`pp_page`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `player_positions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_positions` (
  `reg_id` int(11) NOT NULL,
  `slot` tinyint(4) NOT NULL,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `a` float NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `colour` tinyint(4) NOT NULL DEFAULT 0,
  `name` varchar(24) NOT NULL DEFAULT '',
  PRIMARY KEY (`reg_id`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `player_toymeta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_toymeta` (
  `reg_id` int(11) NOT NULL,
  `worn` tinyint(4) NOT NULL DEFAULT 1,
  `hidden` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `player_toysets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_toysets` (
  `reg_id` int(11) NOT NULL,
  `set_id` tinyint(4) NOT NULL,
  `slot` tinyint(4) NOT NULL,
  `model` int(11) NOT NULL DEFAULT 0,
  `bone` tinyint(4) NOT NULL DEFAULT 1,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `rx` float NOT NULL DEFAULT 0,
  `ry` float NOT NULL DEFAULT 0,
  `rz` float NOT NULL DEFAULT 0,
  `sx` float NOT NULL DEFAULT 1,
  `sy` float NOT NULL DEFAULT 1,
  `sz` float NOT NULL DEFAULT 1,
  PRIMARY KEY (`reg_id`,`set_id`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `player_vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_vehicles` (
  `pv_id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `colour1` smallint(6) NOT NULL DEFAULT 0,
  `colour2` smallint(6) NOT NULL DEFAULT 0,
  `paintjob` smallint(6) NOT NULL DEFAULT -1,
  `plate` varchar(12) NOT NULL DEFAULT '*',
  `name` varchar(48) NOT NULL DEFAULT '',
  `bought_at` int(11) NOT NULL DEFAULT 0,
  `mods` varchar(140) NOT NULL DEFAULT '',
  `neon` int(11) NOT NULL DEFAULT 0,
  `price` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`pv_id`),
  KEY `ridx` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `players`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `players` (
  `reg_id` int(7) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Players Registration ID',
  `name` varchar(24) NOT NULL COMMENT 'Player''s Name',
  `IP` varchar(16) NOT NULL COMMENT 'Players IP',
  `pass` varchar(42) NOT NULL COMMENT 'Players Password',
  `email` varchar(40) NOT NULL DEFAULT '*' COMMENT 'Players Email',
  `adminlevel` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Player''s Admin Level',
  `helper` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Server Helper.',
  `premium` tinyint(2) unsigned NOT NULL DEFAULT 0 COMMENT 'Premium Level',
  `gold_coins` mediumint(6) unsigned DEFAULT 0 COMMENT 'Gold Coins (Credits)',
  `hours` mediumint(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Online Hours',
  `minutes` tinyint(2) unsigned NOT NULL DEFAULT 0 COMMENT 'Online Minutes',
  `seconds` tinyint(2) unsigned NOT NULL DEFAULT 0 COMMENT 'Online Seconds',
  `kills` int(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Kills',
  `deaths` int(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Deaths',
  `money` int(11) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Cash',
  `bmoney` int(11) unsigned NOT NULL DEFAULT 0 COMMENT 'Bank Money',
  `score` mediumint(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Score',
  `group_id` smallint(4) NOT NULL DEFAULT -1 COMMENT 'Player''s Group',
  `group_rank` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Players Group Rank',
  `saveskin` smallint(4) unsigned NOT NULL DEFAULT 999 COMMENT 'Player''s Saved Skin',
  `autoLogin` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Auto Login',
  `spawnplace` tinyint(3) NOT NULL DEFAULT -1 COMMENT 'Player Spawn Area',
  `weapon_set` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Players Weapon Set',
  `seepms` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'View PMs (Admin Only)',
  `specoff` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Toggle Spectate',
  `hidden` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Hidden (Admin Only)',
  `autotune` tinyint(1) unsigned NOT NULL DEFAULT 1 COMMENT 'Vehicle AutoTune',
  `cookies` mediumint(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Cookies',
  `events_won` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Events Won',
  `races_won` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Races Won',
  `parkours_won` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Parkours Won',
  `duels_won` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Duels Won',
  `fallouts` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Fallout Wins',
  `derby_wins` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Derby Wins',
  `MB_found` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Moneybags Found',
  `cookiejars` mediumint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Cookie Jars Found',
  `keyflip` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Speedbreak',
  `savedvehicle` mediumint(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Saved Vehicle',
  `speedboost` float unsigned NOT NULL DEFAULT 1.3 COMMENT 'Player Speedboost',
  `bounce` tinyint(1) unsigned NOT NULL DEFAULT 1,
  `superman` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `wheels` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Players default wheels',
  `reg_time` varchar(20) NOT NULL COMMENT 'Registration Date',
  `last_time` varchar(20) NOT NULL COMMENT 'Last Online Date',
  `color` int(11) NOT NULL DEFAULT 0 COMMENT 'Player Nick Color',
  `chat_color` int(11) NOT NULL DEFAULT 0 COMMENT 'Chat Color (VIP)',
  `id_color` int(11) NOT NULL DEFAULT 0 COMMENT 'Player ID Color',
  `goto` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Toggle Player Teleporting',
  `autofix` tinyint(1) unsigned NOT NULL DEFAULT 1 COMMENT 'Toggle Vehicle Repair',
  `god` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Player God Mode',
  `rtests` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Reactions Won',
  `maths` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Math Questions Answered',
  `arrests` bigint(6) NOT NULL DEFAULT 0 COMMENT 'Player''s Arrests',
  `takedowns` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'CnR Takedowns',
  `robberies` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'CnR Robberies',
  `probberies` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'CnR Player Robberies',
  `times_arrested` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'CnR Times Arrested',
  `cop_kills` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Cops Killed in CnR.',
  `speedo` tinyint(1) unsigned NOT NULL DEFAULT 1 COMMENT 'Speedo Meter',
  `killstreak` smallint(3) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Highest Killstreak',
  `active` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Online',
  `hideMSGs` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Hide Server Messages',
  `duels_off` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT 'Toggle Duel Invitations',
  `plate` varchar(15) NOT NULL DEFAULT '*' COMMENT 'Vehicle Plate',
  `time` tinyint(2) NOT NULL DEFAULT -1 COMMENT 'Player Time',
  `weather` tinyint(2) NOT NULL DEFAULT -1 COMMENT 'Player Weather',
  `description` varchar(60) NOT NULL DEFAULT 'None.',
  `country` varchar(30) NOT NULL DEFAULT '*' COMMENT 'Player Country',
  `namechange_date` int(12) NOT NULL DEFAULT 0 COMMENT 'Name Change Date',
  `v_expired` int(12) NOT NULL DEFAULT 0 COMMENT 'Premium Expiration Date',
  `Muted` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Mute Time',
  `Jailed` smallint(4) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Jail Time',
  `report_points` mediumint(6) unsigned NOT NULL DEFAULT 0 COMMENT 'Player Report Points',
  `house_id` smallint(4) NOT NULL DEFAULT -1 COMMENT 'Player House ID',
  `gotpresent` int(12) NOT NULL DEFAULT 0 COMMENT 'Christmas Present',
  `togpms` tinyint(1) NOT NULL DEFAULT 0,
  `togevent` tinyint(1) NOT NULL DEFAULT 0,
  `hitsound` tinyint(1) NOT NULL DEFAULT 0,
  `cbugtime` int(11) NOT NULL DEFAULT 0,
  `togmsg` int(1) NOT NULL DEFAULT 1,
  `fstyle` int(2) NOT NULL DEFAULT 4,
  `passchanged` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Password expiry, usually used for breaches.',
  `admOnTime` int(11) NOT NULL DEFAULT 0,
  `gSpawnX` float NOT NULL DEFAULT 0,
  `gSpawnY` float NOT NULL DEFAULT 0,
  `gSpawnZ` float NOT NULL DEFAULT 0,
  `pSpawnX` float NOT NULL DEFAULT 0,
  `pSpawnY` float NOT NULL DEFAULT 0,
  `pSpawnZ` float NOT NULL DEFAULT 0,
  `pSpawnA` float NOT NULL DEFAULT 0,
  `pmhidden` int(11) NOT NULL DEFAULT 0,
  `TogArmour` int(11) DEFAULT 0,
  `bschat` int(11) DEFAULT NULL,
  `JailedReason` varchar(50) DEFAULT NULL,
  `togcorty` int(11) DEFAULT NULL,
  `discord_id` varchar(29) DEFAULT NULL,
  `pubg_wins` int(5) NOT NULL DEFAULT 0 COMMENT 'PUBG Wins',
  `pubg_kills` int(5) NOT NULL DEFAULT 0 COMMENT 'PUBG Kills',
  `pubg_deaths` int(5) NOT NULL DEFAULT 0 COMMENT 'PUBG Deaths',
  `pubg_killpoints` int(5) NOT NULL DEFAULT 0 COMMENT 'PUBG Kill Points',
  `pubg_rankpoints` int(5) NOT NULL DEFAULT 0 COMMENT 'PUBG Rank Points',
  `Materials` int(5) NOT NULL DEFAULT 0 COMMENT 'Player Total Materials',
  `MaterialBanned` int(5) NOT NULL DEFAULT 0 COMMENT 'Material Banned',
  `TogTag` int(3) NOT NULL DEFAULT 0 COMMENT 'Toggle gTag',
  `LastTag` int(11) NOT NULL DEFAULT 1,
  `rent_refund` int(11) NOT NULL DEFAULT 0,
  `rent_ended` tinyint(1) NOT NULL DEFAULT 0,
  `group_role` varchar(40) NOT NULL DEFAULT '',
  `last_seen` int(11) NOT NULL DEFAULT 0,
  `wset1` varchar(140) NOT NULL DEFAULT '',
  `wset2` varchar(140) NOT NULL DEFAULT '',
  `wset3` varchar(140) NOT NULL DEFAULT '',
  `godmode` tinyint(4) NOT NULL DEFAULT 0,
  `wsetlast` tinyint(4) NOT NULL DEFAULT -1,
  `cnr_wanted` int(11) NOT NULL DEFAULT 0,
  `cnr_jail` int(11) NOT NULL DEFAULT 0,
  `cnr_guns` varchar(200) NOT NULL DEFAULT '',
  `box_kind` int(11) NOT NULL DEFAULT -1,
  `box_count` int(11) NOT NULL DEFAULT 0,
  `drug_kind` int(11) NOT NULL DEFAULT -1,
  `drug_count` int(11) NOT NULL DEFAULT 0,
  `cnr_armour` int(11) NOT NULL DEFAULT 0,
  `pass_hash` varchar(160) NOT NULL DEFAULT '',
  `pass_salt` varchar(160) NOT NULL DEFAULT '',
  `pass_iter` int(11) NOT NULL DEFAULT 0,
  `pass_bc` varchar(64) NOT NULL DEFAULT '',
  `freeroam_score` int(11) NOT NULL DEFAULT 0,
  `dm_score` int(11) NOT NULL DEFAULT 0,
  `cnr_score` int(11) NOT NULL DEFAULT 0,
  `derby_score` int(11) NOT NULL DEFAULT 0,
  `races_score` int(11) NOT NULL DEFAULT 0,
  `fallouts_score` int(11) NOT NULL DEFAULT 0,
  `cnr_side` int(11) NOT NULL DEFAULT 0,
  `gpci` varchar(64) NOT NULL DEFAULT '',
  `country_shown` varchar(43) NOT NULL DEFAULT '',
  `isp_shown` varchar(64) NOT NULL DEFAULT '',
  PRIMARY KEY (`reg_id`),
  UNIQUE KEY `idx_name` (`name`),
  KEY `name` (`name`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=DYNAMIC COMMENT='Player Data Storage';
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `pw_reset`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pw_reset` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` int(11) NOT NULL,
  `name` varchar(24) NOT NULL DEFAULT '',
  `email` varchar(64) NOT NULL DEFAULT '',
  `code` varchar(64) NOT NULL DEFAULT '',
  `made` int(11) NOT NULL DEFAULT 0,
  `used` int(11) NOT NULL DEFAULT 0,
  `sent` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `reg_id` (`reg_id`),
  KEY `sent` (`sent`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `racetimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `racetimes` (
  `raceid` smallint(3) NOT NULL AUTO_INCREMENT,
  `race` varchar(32) NOT NULL,
  `holder` varchar(24) NOT NULL DEFAULT 'NONE',
  `regid` bigint(10) NOT NULL DEFAULT -1,
  `ms` mediumint(7) NOT NULL DEFAULT 0,
  `time` int(12) DEFAULT NULL,
  PRIMARY KEY (`raceid`),
  KEY `race` (`race`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `recover`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `recover` (
  `RecoverKey` varchar(255) DEFAULT NULL,
  `Username` varchar(255) DEFAULT NULL,
  `IP` varchar(255) DEFAULT NULL,
  `Date` varchar(255) DEFAULT NULL,
  `E-Mail` varchar(255) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `SessID` varchar(30) NOT NULL,
  `Username` text NOT NULL,
  `Password` text NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `soldhouses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `soldhouses` (
  `name` varchar(24) NOT NULL,
  `hID` mediumint(4) unsigned NOT NULL DEFAULT 0,
  `hbuyer` varchar(24) NOT NULL,
  `hprice` int(12) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`name`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `static_vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `static_vehicles` (
  `sv_id` int(11) NOT NULL AUTO_INCREMENT,
  `ownername` varchar(24) NOT NULL,
  `model` int(11) NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `a` float NOT NULL,
  `col1` int(11) DEFAULT 0,
  `col2` int(11) DEFAULT 0,
  `world` int(11) DEFAULT 0,
  `created` int(11) DEFAULT 0,
  `namecolor` int(11) DEFAULT -1,
  PRIMARY KEY (`sv_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task` (
  `Name` varchar(24) NOT NULL DEFAULT '0',
  `TaskCompleted_0` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_1` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_2` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_3` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_4` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_5` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_6` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_7` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_8` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_9` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_10` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_11` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_12` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_13` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_14` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_15` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_16` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_17` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_18` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_19` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_20` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_21` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_22` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_23` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_24` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_25` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_26` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_27` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_28` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_29` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_30` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_31` int(3) NOT NULL DEFAULT 0,
  `TaskCompleted_32` int(3) NOT NULL DEFAULT 0,
  `TaskGiven_0` int(3) NOT NULL DEFAULT 0,
  `TaskAch_0` int(3) NOT NULL DEFAULT 0,
  `TaskCount_0` int(3) NOT NULL DEFAULT 0,
  `TaskNumber_0` int(3) NOT NULL DEFAULT 0,
  `TaskGiven_1` int(3) NOT NULL DEFAULT 0,
  `TaskAch_1` int(3) NOT NULL DEFAULT 0,
  `TaskCount_1` int(3) NOT NULL DEFAULT 0,
  `TaskNumber_1` int(3) NOT NULL DEFAULT 0,
  `TaskGiven_2` int(3) NOT NULL DEFAULT 0,
  `TaskAch_2` int(3) NOT NULL DEFAULT 0,
  `TaskCount_2` int(3) NOT NULL DEFAULT 0,
  `TaskNumber_2` int(3) NOT NULL DEFAULT 0,
  `TaskIssued` int(3) NOT NULL DEFAULT -1
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tower_floors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tower_floors` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `tower_name` varchar(32) NOT NULL,
  `floor_name` varchar(32) NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `floor_order` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tower_terrace`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tower_terrace` (
  `id` int(11) NOT NULL,
  `inx` float NOT NULL DEFAULT 0,
  `iny` float NOT NULL DEFAULT 0,
  `inz` float NOT NULL DEFAULT 0,
  `ina` float NOT NULL DEFAULT 0,
  `outx` float NOT NULL DEFAULT 0,
  `outy` float NOT NULL DEFAULT 0,
  `outz` float NOT NULL DEFAULT 0,
  `outa` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `toys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `toys` (
  `ID` mediumint(6) unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(24) NOT NULL,
  `Slot0_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot0_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot0_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot1_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot1_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZRot` float(20,2) NOT NULL DEFAULT 0.00,
  `Slot1_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot2_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot2_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot3_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot3_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot4_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot4_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_Model` mediumint(5) unsigned NOT NULL DEFAULT 0,
  `Slot5_Bone` smallint(2) unsigned NOT NULL DEFAULT 0,
  `Slot5_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_attach`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_attach` (
  `va_id` int(11) NOT NULL AUTO_INCREMENT,
  `pv_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `kind` tinyint(4) NOT NULL DEFAULT 0,
  `slot` tinyint(4) NOT NULL DEFAULT 0,
  `model` int(11) NOT NULL DEFAULT 0,
  `ox` float NOT NULL DEFAULT 0,
  `oy` float NOT NULL DEFAULT 0,
  `oz` float NOT NULL DEFAULT 0,
  `rx` float NOT NULL DEFAULT 0,
  `ry` float NOT NULL DEFAULT 0,
  `rz` float NOT NULL DEFAULT 0,
  `va_text` varchar(64) NOT NULL DEFAULT '',
  `fsize` int(11) NOT NULL DEFAULT 40,
  `va_font` varchar(24) NOT NULL DEFAULT 'Arial',
  PRIMARY KEY (`va_id`),
  KEY `pv_id` (`pv_id`),
  KEY `reg_id` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicle_market`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_market` (
  `pv_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `market_name` varchar(48) NOT NULL,
  `price` int(11) NOT NULL,
  `listed_at` int(11) NOT NULL,
  PRIMARY KEY (`pv_id`),
  KEY `reg_id` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `ID` mediumint(6) unsigned NOT NULL AUTO_INCREMENT,
  `Owner` varchar(24) NOT NULL,
  `Model` mediumint(6) NOT NULL,
  `Price` int(10) NOT NULL,
  `Locked` tinyint(1) NOT NULL DEFAULT 1,
  `PaintJob` smallint(3) NOT NULL DEFAULT -1,
  `Color1` smallint(3) NOT NULL DEFAULT 0,
  `Color2` smallint(3) NOT NULL DEFAULT 0,
  `Plate` varchar(12) NOT NULL DEFAULT '*',
  `Mod1` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod2` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod3` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod4` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod5` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod6` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod7` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod8` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod9` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod10` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod11` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod12` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod13` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod14` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod15` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod16` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Mod17` smallint(5) unsigned NOT NULL DEFAULT 0,
  `Model_2` mediumint(6) NOT NULL DEFAULT 0,
  `Price_2` int(10) NOT NULL DEFAULT 0,
  `Paintjob_2` smallint(3) NOT NULL DEFAULT -1,
  `Color1_2` smallint(3) NOT NULL DEFAULT 0,
  `Color2_2` smallint(3) NOT NULL DEFAULT 0,
  `Model_3` mediumint(5) NOT NULL DEFAULT 0,
  `Price_3` int(10) NOT NULL DEFAULT 0,
  `Paintjob_3` smallint(3) NOT NULL DEFAULT -1,
  `Color1_3` smallint(3) NOT NULL DEFAULT 0,
  `Color2_3` smallint(3) NOT NULL DEFAULT 0,
  `VehicleCount` int(11) DEFAULT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_creations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_creations` (
  `vc_id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_reg` int(11) NOT NULL,
  `vc_type` tinyint(4) NOT NULL,
  `slot` int(11) NOT NULL,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `a` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `vc_text` varchar(128) NOT NULL DEFAULT '',
  `font` varchar(24) NOT NULL DEFAULT 'Arial',
  `fsize` int(11) NOT NULL DEFAULT 24,
  `skin` int(11) NOT NULL DEFAULT 0,
  `anim` int(11) NOT NULL DEFAULT 0,
  `created` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`vc_id`),
  KEY `owner_reg` (`owner_reg`),
  KEY `vc_type` (`vc_type`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_islands`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_islands` (
  `isl_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL DEFAULT 0,
  `owner_name` varchar(24) NOT NULL DEFAULT '',
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `locked` int(11) NOT NULL DEFAULT 0,
  `music` varchar(160) NOT NULL DEFAULT '',
  PRIMARY KEY (`isl_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_pickups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_pickups` (
  `vp_id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` int(11) NOT NULL,
  `kind` tinyint(4) NOT NULL DEFAULT 0,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `a` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `pair_x` float NOT NULL DEFAULT 0,
  `pair_y` float NOT NULL DEFAULT 0,
  `pair_z` float NOT NULL DEFAULT 0,
  `pair_a` float NOT NULL DEFAULT 0,
  `pair_set` tinyint(4) NOT NULL DEFAULT 0,
  `created` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`vp_id`),
  KEY `reg_id` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_zone_builders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_zone_builders` (
  `zone_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `added_by` int(11) NOT NULL DEFAULT 0,
  `added_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`zone_id`,`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_zone_cars`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_zone_cars` (
  `car_id` int(11) NOT NULL AUTO_INCREMENT,
  `zone_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `slot` int(11) NOT NULL,
  `model` int(11) NOT NULL,
  `x` float NOT NULL,
  `y` float NOT NULL,
  `z` float NOT NULL,
  `a` float NOT NULL,
  `made_at` int(11) NOT NULL,
  PRIMARY KEY (`car_id`),
  UNIQUE KEY `one_slot` (`zone_id`,`reg_id`,`slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_zones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_zones` (
  `zone_id` int(11) NOT NULL,
  `reg_id` int(11) NOT NULL,
  `claimed_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`zone_id`),
  KEY `ridx` (`reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `vip_zones_blocked`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `vip_zones_blocked` (
  `zone_id` int(11) NOT NULL,
  PRIMARY KEY (`zone_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `web_adminactivity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_adminactivity` (
  `reg_id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `time` varchar(20) NOT NULL,
  `week` int(11) NOT NULL,
  `year` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `web_groups_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_groups_images` (
  `groupID` int(11) NOT NULL,
  `image_uri` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `web_news`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_news` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `posted_by` varchar(100) NOT NULL,
  `title` varchar(100) NOT NULL,
  `body` mediumtext NOT NULL,
  `date` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `web_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_test` (
  `name` varchar(30) NOT NULL,
  `page` varchar(100) NOT NULL,
  `ip` varchar(20) NOT NULL,
  `timestamp` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `web_weeklyhours`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_weeklyhours` (
  `playerID` int(11) NOT NULL,
  `admin_name` varchar(40) NOT NULL,
  `admin_hours` varchar(40) NOT NULL,
  `year` int(11) NOT NULL,
  `week` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `interiors` WRITE;
/*!40000 ALTER TABLE `interiors` DISABLE KEYS */;
INSERT INTO `interiors` VALUES
('Luxury 1',235.341,1189.18,1080.26,358.923,235.294,1186.68,1080.26,3,128400,0,14,0,0,0,0,0,0,0,0,0,0,0),
('Normal 1',228.793,1114.04,1080.99,267.174,226.296,1114.17,1080.99,5,143900,0,16,0,0,0,0,0,0,0,0,0,0,0),
('Normal 2',295.246,1475.16,1080.26,359.321,295.217,1472.66,1080.26,15,112600,0,17,0,0,0,0,0,0,0,0,0,0,0),
('Normal 3',2194.37,-1204,1049.02,443.235,2196.85,-1204.29,1049.02,6,104300,0,18,0,0,0,0,0,0,0,0,0,0,0),
('Luxury 2',140.179,1369.19,1083.86,359.226,140.28,1365.92,1083.85,5,5000000,0,19,0,0,0,0,0,0,0,0,0,0,0),
('Normal 4',22.4868,1406.05,1084.43,366.977,22.7905,1403.56,1084.43,5,167200,0,20,0,0,0,0,0,0,0,0,0,0,0),
('Luxury 3',234.009,1066.3,1084.21,363.144,234.146,1063.8,1084.21,6,189500,0,21,0,0,0,0,0,0,0,0,0,0,0),
('Club House',963.037,-53.3269,1001.12,452.077,965.535,-53.2363,1001.12,3,6340000,0,4,0,0,0,0,0,0,0,0,0,0,0),
('Luxury 4',2324.45,-1145.28,1050.71,357.587,2324.41,-1149.54,1050.71,12,3000000,0,22,0,0,0,0,0,0,0,0,0,0,0),
('Unrenovated Luxury One',446.958,1399.9,1084.3,364.252,447.143,1397.4,1084.3,2,156700,0,15,0,0,0,0,0,0,0,0,0,0,0),
('Madd Doggs Mansion',1263.73,-785.244,1091.91,274.453,1261.24,-785.438,1091.91,5,14800000,0,23,0,0,0,0,0,0,0,0,0,0,0),
('CJs House',2496.57,-1694.54,1014.74,191.634,2496.06,-1692.09,1014.74,3,13250000,0,3,0,0,0,0,0,0,0,0,0,0,0),
('Ryders House',2455.38,-1704.14,1013.51,352.181,2455.61,-1706.88,1013.51,2,7150000,0,24,0,0,0,0,0,0,0,0,0,0,0),
('Strip Club',1205.89,-10.8427,1000.92,347.893,1204.78,-13.488,1000.92,2,9600000,0,25,0,0,0,0,0,0,0,0,0,0,0),
('Crack House',319.138,1117.16,1083.88,345.349,318.505,1114.74,1083.88,5,6850000,0,5,0,0,0,0,0,0,0,0,0,0,0),
('Abandoned AC Tower',419.894,2537.12,10,0,422.569,2536.43,10,10,25000,0,31,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 1',1858.45,-1708.88,1720.87,267.193,1855.21,-1709.08,1720.07,0,8930000,0,7,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 2',280.075,1852.22,995.236,270.119,276.679,1852.03,994.236,0,9180000,0,8,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 3',-2161.86,642.75,1052.47,92.5147,-2158.57,643.142,1052.47,1,10470000,0,9,0,0,0,0,0,0,0,0,0,0,0),
('Beach House',3580.91,-2528.32,5.2898,259.753,3577.66,-2527.69,5.2898,0,7720000,0,1,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 4',302.046,1273.89,1080.95,181.479,302.284,1276.43,1080.95,0,11360000,0,10,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 5',-118.786,-352.277,1294.99,3.4652,-118.678,-355.575,1294.94,0,14150000,0,11,0,0,0,0,0,0,0,0,0,0,0),
('Candys Bar',935.133,5.086,1000.98,200.019,934.605,8.0554,1000.99,3,12580000,0,2,0,0,0,0,0,0,0,0,0,0,0),
('Custom Interior 6',324.271,-1581.52,10.1469,175.469,324.263,-1579.25,10.1469,0,1200000,0,12,0,1,0,0,0,0,0,0,0,0,0),
('Fancy Interior',-2132.14,3222.19,180.517,180.517,-2132.08,3224.45,180.517,0,10940000,0,13,0,0,0,0,0,0,0,0,0,0,0),
('Aqua Interior',1963.5,-854.156,126.504,90.209,1967.9,-854.286,126.504,0,11830000,0,0,0,0,0,0,0,0,0,0,0,0,0),
('Trash Thugs Interior',1862.47,-2399.82,2307.91,3.834,1862.31,-2401.18,2307.91,0,13690000,0,26,0,0,0,0,0,0,0,0,0,0,0),
('Crack Palace',2543.66,-1303.93,1025.07,0,2541.54,-1303.89,1025.07,2,15000000,0,6,0,0,0,0,0,0,0,0,0,0,0),
('Sweets House',2527.02,-1679.21,1015.5,0,2524.69,-1679.33,1015.5,1,11400000,0,27,0,0,0,0,0,0,0,0,0,0,0),
('Wu Zi Mus',-2158.67,642.09,1052.38,0,-2158.67,639.59,1052.38,1,12750000,0,28,0,0,0,0,0,0,0,0,0,0,0),
('Jefferson Motel',2217.28,-1150.53,1025.8,0,2214.39,-1150.51,1025.8,15,6480000,0,29,0,0,2239.2,-1192.54,1033.8,2193.19,-1151.27,33.524,0,863,0),
('Atrium',1727.29,-1642.95,20.2254,0,1726.95,-1638.19,20.223,18,20000000,0,30,0,0,0,0,0,0,0,0,0,0,0),
('Tower Office 2',1794.95,-1299.12,22.2109,219.643,1791.1,-1298.13,22.2109,0,320000000,0,32,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 3',1794.95,-1299.12,27.6719,219.643,1791.1,-1298.13,27.6719,0,320000000,0,33,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 4',1794.95,-1299.12,33.125,219.643,1791.1,-1298.13,33.125,0,320000000,0,34,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 5',1794.95,-1299.12,38.5781,219.643,1791.1,-1298.13,38.5781,0,320000000,0,35,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 6',1794.95,-1299.12,44.0391,219.643,1791.1,-1298.13,44.0391,0,320000000,0,36,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 7',1794.95,-1299.12,49.4453,219.643,1791.1,-1298.13,49.4453,0,320000000,0,37,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 8',1794.95,-1299.12,54.9063,219.643,1791.1,-1298.13,54.9063,0,320000000,0,38,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 9',1794.95,-1299.12,60.3594,219.643,1791.1,-1298.13,60.3594,0,320000000,0,39,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 10',1794.95,-1299.12,65.8125,219.643,1791.1,-1298.13,65.8125,0,320000000,0,40,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 11',1794.95,-1299.12,71.2734,219.643,1791.1,-1298.13,71.2734,0,320000000,0,41,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 12',1794.95,-1299.12,76.6719,219.643,1791.1,-1298.13,76.6719,0,320000000,0,42,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 13',1794.95,-1299.12,82.1328,219.643,1791.1,-1298.13,82.1328,0,320000000,0,43,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 14',1794.95,-1299.12,87.5859,219.643,1791.1,-1298.13,87.5859,0,320000000,0,44,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 15',1794.95,-1299.12,93.0391,219.643,1791.1,-1298.13,93.0391,0,320000000,0,45,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 16',1794.95,-1299.12,98.5,219.643,1791.1,-1298.13,98.5,0,320000000,0,46,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 17',1794.95,-1299.12,103.898,219.643,1791.1,-1298.13,103.898,0,320000000,0,47,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 18',1794.95,-1299.12,109.359,219.643,1791.1,-1298.13,109.359,0,320000000,0,48,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 19',1794.95,-1299.12,114.812,219.643,1791.1,-1298.13,114.812,0,320000000,0,49,0,1,0,0,0,0,0,0,0,0,1),
('Tower Office 20',1794.95,-1299.12,120.266,219.643,1791.1,-1298.13,120.266,0,320000000,0,50,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F8',300.061,-1622.11,78.509,293.13,296.159,-1623.89,78.508,0,500000,0,66,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F8',272.59,-1617.19,78.508,26.969,275.048,-1620.12,78.508,0,500000,0,65,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F7',300.061,-1622.11,74.008,293.13,296.159,-1623.89,74.007,0,500000,0,64,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right',272.59,-1617.19,47,26.969,275.048,-1620.12,47,0,500000,0,52,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F2',272.59,-1617.19,51.501,26.969,275.048,-1620.12,51.501,0,500000,0,53,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F2',300.061,-1622.11,51.502,293.13,296.159,-1623.89,51.501,0,500000,0,54,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F3',272.59,-1617.19,56.002,26.969,275.048,-1620.12,56.002,0,500000,0,55,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F3',300.061,-1622.11,56.004,293.13,296.159,-1623.89,56.002,0,500000,0,56,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F4',272.59,-1617.19,60.503,26.969,275.048,-1620.12,60.503,0,500000,0,57,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F4',300.061,-1622.11,60.505,293.13,296.159,-1623.89,60.503,0,500000,0,58,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F5',272.59,-1617.19,65.004,26.969,275.048,-1620.12,65.004,0,500000,0,59,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F5',300.061,-1622.11,65.006,293.13,296.159,-1623.89,65.004,0,500000,0,60,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F7',272.59,-1617.19,74.007,26.969,275.048,-1620.12,74.007,0,500000,0,63,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F6',300.061,-1622.11,69.507,293.13,296.159,-1623.89,69.506,0,500000,0,62,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F6',272.59,-1617.19,69.506,26.969,275.048,-1620.12,69.506,0,500000,0,61,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left',300.061,-1622.11,47.001,293.13,296.159,-1623.89,47,0,500000,0,51,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F9',272.59,-1617.19,83.009,26.969,275.048,-1620.12,83.009,0,500000,0,67,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F9',300.061,-1622.11,83.01,293.13,296.159,-1623.89,83.009,0,500000,0,68,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F10',272.59,-1617.19,87.51,26.969,275.048,-1620.12,87.51,0,500000,0,69,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F10',300.061,-1622.11,87.511,293.13,296.159,-1623.89,87.51,0,500000,0,70,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F11',272.59,-1617.19,92.011,26.969,275.048,-1620.12,92.011,0,500000,0,71,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F11',300.061,-1622.11,92.012,293.13,296.159,-1623.89,92.011,0,500000,0,72,0,1,0,0,0,0,0,0,0,0,1),
('Dream Right F12',272.59,-1617.19,96.512,26.969,275.048,-1620.12,96.512,0,500000,0,73,0,1,0,0,0,0,0,0,0,0,1),
('Dream Left F12',300.061,-1622.11,96.513,293.13,296.159,-1623.89,96.512,0,500000,0,74,0,1,0,0,0,0,0,0,0,0,1),
('Mafia Interior',880.894,1918.09,-88.988,90.801,887.736,1918.14,-88.974,0,50000000,0,75,0,0,0,0,0,0,0,0,0,0,0),
('Triad Mafia Interior',2635.7,1181.93,-47.707,88.982,2639.14,1181.88,-47.707,0,50000000,0,76,0,0,0,0,0,0,0,0,0,0,0),
('Mafia Mansion',1199.79,1912.67,-89.1,185.181,1198.5,1916.44,-89.1,0,50000000,0,77,0,0,0,0,0,0,0,0,0,0,0);
/*!40000 ALTER TABLE `interiors` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

