-- MySQL dump 10.13  Distrib 5.7.26, for Linux (x86_64)
--
-- Host: localhost    Database: xsf_server
-- ------------------------------------------------------
-- Server version	5.7.26-0ubuntu0.18.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `BadSports`
--

DROP TABLE IF EXISTS `BadSports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `BadSports` (
  `BSP_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(24) DEFAULT NULL,
  `IP` varchar(16) DEFAULT NULL,
  `Admin` varchar(24) DEFAULT NULL,
  `Reason` varchar(50) DEFAULT NULL,
  `Date` int(11) DEFAULT NULL,
  `Days` int(11) DEFAULT NULL,
  PRIMARY KEY (`BSP_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `BlackListedIPs`
--

DROP TABLE IF EXISTS `BlackListedIPs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `BlackListedIPs` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `ip` varchar(24) NOT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM AUTO_INCREMENT=33 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `CommandsBlock`
--

DROP TABLE IF EXISTS `CommandsBlock`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `CommandsBlock` (
  `Name` varchar(24) DEFAULT NULL,
  `Admin` varchar(24) DEFAULT NULL,
  `Reason` varchar(60) DEFAULT NULL,
  `Time` int(11) DEFAULT NULL,
  `Date` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `UpdateAdminCheck`
--

DROP TABLE IF EXISTS `UpdateAdminCheck`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `UpdateAdminCheck` (
  `LastTime` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `accounts`
--

DROP TABLE IF EXISTS `accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(24) NOT NULL,
  `password` varchar(128) NOT NULL DEFAULT 'NoData',
  `salt` varchar(32) NOT NULL DEFAULT 'NoData',
  `password_old` varchar(40) NOT NULL DEFAULT 'NoData',
  `version` varchar(20) DEFAULT NULL,
  `serial` varchar(64) DEFAULT NULL,
  `email` varchar(25) NOT NULL DEFAULT 'NoData',
  `admin` tinyint(3) unsigned NOT NULL,
  `mapper` tinyint(3) unsigned NOT NULL,
  `score` mediumint(8) unsigned NOT NULL,
  `money` int(11) NOT NULL,
  `bank` int(11) NOT NULL,
  `pvslots` tinyint(3) unsigned NOT NULL,
  `kills` mediumint(8) unsigned NOT NULL,
  `deaths` mediumint(8) unsigned NOT NULL,
  `time` int(10) unsigned NOT NULL,
  `skin` int(5) NOT NULL DEFAULT '-1',
  `bounty` int(10) unsigned NOT NULL,
  `payday` tinyint(4) NOT NULL,
  `reactions` smallint(5) unsigned NOT NULL,
  `maths` smallint(5) unsigned NOT NULL,
  `gangid` int(10) unsigned NOT NULL,
  `gangrank` tinyint(4) NOT NULL,
  `winderby` smallint(5) unsigned NOT NULL,
  `winrace` smallint(5) unsigned NOT NULL,
  `wintdm` smallint(5) unsigned NOT NULL,
  `winfallout` smallint(5) unsigned NOT NULL,
  `wingungame` smallint(5) unsigned NOT NULL,
  `wanteds` smallint(5) unsigned NOT NULL,
  `duelwins` mediumint(8) unsigned NOT NULL,
  `duellost` mediumint(8) unsigned NOT NULL,
  `vip` tinyint(3) unsigned NOT NULL,
  `medkits` smallint(5) unsigned NOT NULL,
  `regdate` int(10) unsigned NOT NULL,
  `regip` varchar(16) DEFAULT NULL,
  `lastlogin` int(10) unsigned NOT NULL,
  `lastnc` int(10) unsigned NOT NULL,
  `timeskick` int(10) unsigned NOT NULL,
  `timeslogin` int(10) unsigned NOT NULL,
  `weaponset` int(5) NOT NULL DEFAULT '0',
  `pubgwins` int(5) NOT NULL DEFAULT '0',
  `auto_login` int(5) NOT NULL DEFAULT '0',
  `allow_teleport` int(5) NOT NULL DEFAULT '1',
  `allow_pm` int(5) NOT NULL DEFAULT '1',
  `fightstyle` int(5) NOT NULL DEFAULT '4',
  `speedo` int(5) NOT NULL DEFAULT '0',
  `namecolor` int(12) NOT NULL DEFAULT '0',
  `blevel` float NOT NULL DEFAULT '1.3',
  `jlevel` float NOT NULL DEFAULT '0.2',
  `house_spawn` int(5) NOT NULL DEFAULT '0',
  `vip_join_msg` int(5) NOT NULL DEFAULT '1',
  `duelinvite` int(5) NOT NULL DEFAULT '1',
  `hitsound` int(5) NOT NULL DEFAULT '1',
  `gtime` int(5) NOT NULL DEFAULT '12',
  `weather` int(5) NOT NULL DEFAULT '1',
  `rewards` int(5) NOT NULL DEFAULT '0',
  `autofix` int(5) NOT NULL DEFAULT '1',
  `antifall` int(5) NOT NULL DEFAULT '1',
  `enter_spawn` int(10) NOT NULL DEFAULT '0',
  `gang_spawn` int(10) NOT NULL DEFAULT '0',
  `gWarnings` int(10) NOT NULL DEFAULT '0',
  `Refund` int(10) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=20845 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `achievements`
--

DROP TABLE IF EXISTS `achievements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `achievements` (
  `ID` int(7) unsigned NOT NULL AUTO_INCREMENT,
  `reg_id` mediumint(7) unsigned NOT NULL,
  `name` varchar(24) CHARACTER SET utf8 NOT NULL,
  `a1` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Grim Reaper',
  `a2` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Mass Killer',
  `a3` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'You''re Rich',
  `a4` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Official Stunter',
  `a5` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a6` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a7` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a8` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a9` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a10` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a11` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a12` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a13` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a14` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a15` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a16` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a17` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a18` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a19` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a20` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a21` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `a22` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Human Calculator',
  `a23` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Derby Pro',
  `a24` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Pro Cop',
  `a25` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Pro Theif',
  `a26` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Pickpocketer',
  `a27` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Ruthless',
  `a28` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'CookieJar Hunter',
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM AUTO_INCREMENT=1237164 DEFAULT CHARSET=latin1 COMMENT='Player Achivements';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `activity`
--

DROP TABLE IF EXISTS `activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `activity` (
  `reg_id` mediumint(7) unsigned NOT NULL DEFAULT '0',
  `name` varchar(21) NOT NULL,
  `IP` varchar(16) NOT NULL,
  `jointime` int(11) unsigned NOT NULL,
  `leavetime` int(11) unsigned NOT NULL DEFAULT '0',
  KEY `reg_id` (`reg_id`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COMMENT='Activity Log';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `adminlog`
--

DROP TABLE IF EXISTS `adminlog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `adminlog` (
  `command` varchar(14) NOT NULL,
  `admin` varchar(21) NOT NULL,
  `adminid` mediumint(7) unsigned NOT NULL,
  `player` varchar(21) NOT NULL DEFAULT '*',
  `playerid` mediumint(7) NOT NULL DEFAULT '-1',
  `str` varchar(128) NOT NULL DEFAULT '*',
  `time` int(11) unsigned NOT NULL,
  KEY `adminid` (`adminid`),
  KEY `playerid` (`playerid`),
  KEY `time` (`time`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `bans`
--

DROP TABLE IF EXISTS `bans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bans` (
  `BanID` smallint(5) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Ban ID',
  `user_banned` varchar(24) NOT NULL COMMENT 'Banned Player Name',
  `bIP` varchar(16) NOT NULL COMMENT 'Banned Player IP',
  `user_banner` varchar(24) NOT NULL DEFAULT '*' COMMENT 'Admin Name',
  `ban_reason` varchar(60) NOT NULL DEFAULT '*' COMMENT 'Ban Reason',
  `ban_timestamp` int(11) unsigned NOT NULL COMMENT 'Ban Date',
  `ban_time` int(11) unsigned NOT NULL COMMENT 'Ban Time (0 = Permenant)',
  PRIMARY KEY (`BanID`)
) ENGINE=MyISAM AUTO_INCREMENT=17815 DEFAULT CHARSET=latin1 ROW_FORMAT=COMPACT;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `cbugtimes`
--

DROP TABLE IF EXISTS `cbugtimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cbugtimes` (
  `regid` int(11) NOT NULL,
  `ms` float NOT NULL,
  `time` int(11) NOT NULL,
  `holder` varchar(24) NOT NULL,
  PRIMARY KEY (`regid`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `comments`
--

DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `comments` (
  `Name` text,
  `Comment` text,
  `Timestamp` text,
  `CKey` text
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `groups`
--

DROP TABLE IF EXISTS `groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `groups` (
  `gID` mediumint(6) NOT NULL AUTO_INCREMENT,
  `gName` varchar(25) NOT NULL,
  `gTag` varchar(24) DEFAULT '' COMMENT 'Group Tag',
  `gFounder` varchar(24) NOT NULL COMMENT 'Group Founder',
  `gScore` int(8) NOT NULL DEFAULT '0',
  `gDate` int(11) NOT NULL DEFAULT '0',
  `gColor` int(11) NOT NULL DEFAULT '-1',
  PRIMARY KEY (`gID`)
) ENGINE=MyISAM AUTO_INCREMENT=2288 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `houses`
--

DROP TABLE IF EXISTS `houses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `houses` (
  `house_id` mediumint(4) NOT NULL AUTO_INCREMENT,
  `hname` varchar(35) NOT NULL,
  `howner` varchar(21) NOT NULL,
  `hlocation` varchar(30) NOT NULL DEFAULT '*',
  `hpass` varchar(24) NOT NULL,
  `last_visited` int(11) unsigned NOT NULL DEFAULT '0',
  `x` float NOT NULL DEFAULT '0',
  `y` float NOT NULL DEFAULT '0',
  `z` float NOT NULL DEFAULT '0',
  `a` float NOT NULL DEFAULT '0',
  `cpx` float NOT NULL DEFAULT '0',
  `cpy` float NOT NULL DEFAULT '0',
  `cpz` float NOT NULL DEFAULT '0',
  `hvalue` int(12) unsigned NOT NULL DEFAULT '500',
  `hforsale` int(12) unsigned NOT NULL DEFAULT '0',
  `hstorage` int(12) unsigned NOT NULL DEFAULT '0',
  `hint` tinyint(2) unsigned NOT NULL DEFAULT '4',
  `hprivacy` tinyint(1) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`house_id`),
  UNIQUE KEY `house_id` (`house_id`),
  KEY `hname` (`hname`)
) ENGINE=MyISAM AUTO_INCREMENT=310 DEFAULT CHARSET=latin1 ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `interiors`
--

DROP TABLE IF EXISTS `interiors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interiors` (
  `int_name` varchar(30) NOT NULL,
  `intx` float NOT NULL DEFAULT '0',
  `inty` float NOT NULL DEFAULT '0',
  `intz` float NOT NULL DEFAULT '0',
  `inta` float NOT NULL DEFAULT '0',
  `cpx` float NOT NULL DEFAULT '0',
  `cpy` float NOT NULL DEFAULT '0',
  `cpz` float NOT NULL DEFAULT '0',
  `interior` tinyint(2) unsigned NOT NULL DEFAULT '0',
  `value` int(12) unsigned NOT NULL DEFAULT '500',
  PRIMARY KEY (`int_name`),
  KEY `int_name` (`int_name`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1 ROW_FORMAT=DYNAMIC;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `kicks`
--

DROP TABLE IF EXISTS `kicks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kicks` (
  `player` varchar(21) NOT NULL,
  `player_ip` varchar(16) NOT NULL,
  `player_regid` mediumint(7) unsigned NOT NULL,
  `admin` varchar(32) NOT NULL DEFAULT 'SYSTEM',
  `admin_regid` mediumint(7) unsigned NOT NULL DEFAULT '0',
  `reason` varchar(128) NOT NULL,
  `time` int(11) unsigned NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `labels`
--

DROP TABLE IF EXISTS `labels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `labels` (
  `Text` varchar(250) DEFAULT NULL,
  `X` float DEFAULT NULL,
  `Y` float DEFAULT NULL,
  `Z` float DEFAULT NULL,
  `VW` int(11) DEFAULT NULL,
  `Reg` int(11) DEFAULT NULL,
  `Owner` varchar(25) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `materials`
--

DROP TABLE IF EXISTS `materials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `materials` (
  `MatID` int(5) NOT NULL DEFAULT '0',
  `MatX` float NOT NULL DEFAULT '0',
  `MatY` float NOT NULL DEFAULT '0',
  `MatZ` float NOT NULL DEFAULT '0',
  `MatRX` float NOT NULL DEFAULT '0',
  `MatRY` float NOT NULL DEFAULT '0',
  `MatRZ` float NOT NULL DEFAULT '0',
  `MatText` varchar(25) NOT NULL DEFAULT '-1',
  `MatFont` varchar(50) NOT NULL DEFAULT 'Arial',
  `MatOwner` varchar(50) NOT NULL DEFAULT '-1',
  `MatColor` int(20) NOT NULL DEFAULT '0',
  `MatSize` int(5) NOT NULL DEFAULT '0',
  `MatBGC` int(5) NOT NULL DEFAULT '0',
  `MatALG` int(5) NOT NULL DEFAULT '0',
  `MatBold` int(5) NOT NULL DEFAULT '0',
  `MatRes` int(5) NOT NULL DEFAULT '0',
  `MatObjectID` int(5) NOT NULL DEFAULT '0',
  `MatIndex` int(5) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `monthlycomp`
--

DROP TABLE IF EXISTS `monthlycomp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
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
) ENGINE=InnoDB AUTO_INCREMENT=343873 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `namechanges`
--

DROP TABLE IF EXISTS `namechanges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `namechanges` (
  `num` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `reg_id` int(7) unsigned NOT NULL,
  `oldname` varchar(21) NOT NULL,
  `newname` varchar(21) NOT NULL,
  `time` int(11) unsigned NOT NULL,
  PRIMARY KEY (`num`),
  KEY `reg_id` (`reg_id`)
) ENGINE=MyISAM AUTO_INCREMENT=30976 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `new_ban`
--

DROP TABLE IF EXISTS `new_ban`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `new_ban` (
  `banid` int(11) NOT NULL COMMENT 'The ban index',
  `accountname` varchar(25) NOT NULL COMMENT 'the banned username',
  `admin` varchar(25) NOT NULL,
  `banip` varchar(18) NOT NULL,
  `unbantime` int(11) NOT NULL,
  `reason` varchar(40) NOT NULL,
  PRIMARY KEY (`banid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `parkourtimes`
--

DROP TABLE IF EXISTS `parkourtimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `parkourtimes` (
  `parkourid` smallint(3) NOT NULL AUTO_INCREMENT,
  `parkour` varchar(24) NOT NULL,
  `holder` varchar(24) NOT NULL DEFAULT 'NONE',
  `regid` bigint(10) NOT NULL DEFAULT '-1',
  `ms` mediumint(7) NOT NULL DEFAULT '0',
  `time` int(12) NOT NULL,
  PRIMARY KEY (`parkourid`)
) ENGINE=MyISAM AUTO_INCREMENT=136 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pcp_login_attempt`
--

DROP TABLE IF EXISTS `pcp_login_attempt`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pcp_login_attempt` (
  `la_id` int(11) NOT NULL AUTO_INCREMENT,
  `la_name` varchar(24) COLLATE utf8_unicode_ci NOT NULL,
  `la_ip` varchar(45) COLLATE utf8_unicode_ci DEFAULT NULL,
  `la_error` int(11) DEFAULT NULL,
  `la_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`la_id`)
) ENGINE=MyISAM AUTO_INCREMENT=103 DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pcp_page_perm`
--

DROP TABLE IF EXISTS `pcp_page_perm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pcp_page_perm` (
  `pp_page` varchar(256) NOT NULL,
  `pp_perm` tinyint(1) NOT NULL DEFAULT '-1',
  PRIMARY KEY (`pp_page`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `players`
--

DROP TABLE IF EXISTS `players`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `players` (
  `reg_id` int(7) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Players Registration ID',
  `name` varchar(24) NOT NULL COMMENT 'Player''s Name',
  `IP` varchar(16) NOT NULL COMMENT 'Players IP',
  `pass` varchar(42) NOT NULL COMMENT 'Players Password',
  `email` varchar(40) NOT NULL DEFAULT '*' COMMENT 'Players Email',
  `adminlevel` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Player''s Admin Level',
  `helper` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Server Helper.',
  `premium` tinyint(2) unsigned NOT NULL DEFAULT '0' COMMENT 'Premium Level',
  `gold_coins` mediumint(6) unsigned DEFAULT '0' COMMENT 'Gold Coins (Credits)',
  `hours` mediumint(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Online Hours',
  `minutes` tinyint(2) unsigned NOT NULL DEFAULT '0' COMMENT 'Online Minutes',
  `seconds` tinyint(2) unsigned NOT NULL DEFAULT '0' COMMENT 'Online Seconds',
  `kills` int(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Kills',
  `deaths` int(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Deaths',
  `money` int(11) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Cash',
  `bmoney` int(11) unsigned NOT NULL DEFAULT '0' COMMENT 'Bank Money',
  `score` mediumint(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Score',
  `group_id` smallint(4) NOT NULL DEFAULT '-1' COMMENT 'Player''s Group',
  `group_rank` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Players Group Rank',
  `saveskin` smallint(4) unsigned NOT NULL DEFAULT '999' COMMENT 'Player''s Saved Skin',
  `autoLogin` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Auto Login',
  `spawnplace` tinyint(3) NOT NULL DEFAULT '-1' COMMENT 'Player Spawn Area',
  `weapon_set` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Players Weapon Set',
  `seepms` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'View PMs (Admin Only)',
  `specoff` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Toggle Spectate',
  `hidden` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Hidden (Admin Only)',
  `autotune` tinyint(1) unsigned NOT NULL DEFAULT '1' COMMENT 'Vehicle AutoTune',
  `cookies` mediumint(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Cookies',
  `events_won` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Events Won',
  `races_won` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Races Won',
  `parkours_won` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Parkours Won',
  `duels_won` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Duels Won',
  `fallouts` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Fallout Wins',
  `derby_wins` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Derby Wins',
  `MB_found` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Moneybags Found',
  `cookiejars` mediumint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Cookie Jars Found',
  `keyflip` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Speedbreak',
  `savedvehicle` mediumint(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Saved Vehicle',
  `speedboost` float unsigned NOT NULL DEFAULT '1.3' COMMENT 'Player Speedboost',
  `bounce` tinyint(1) unsigned NOT NULL DEFAULT '1',
  `superman` tinyint(1) unsigned NOT NULL DEFAULT '0',
  `wheels` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Players default wheels',
  `reg_time` varchar(20) NOT NULL COMMENT 'Registration Date',
  `last_time` varchar(20) NOT NULL COMMENT 'Last Online Date',
  `color` int(11) NOT NULL DEFAULT '0' COMMENT 'Player Nick Color',
  `chat_color` int(11) NOT NULL DEFAULT '0' COMMENT 'Chat Color (VIP)',
  `id_color` int(11) NOT NULL DEFAULT '0' COMMENT 'Player ID Color',
  `goto` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Toggle Player Teleporting',
  `autofix` tinyint(1) unsigned NOT NULL DEFAULT '1' COMMENT 'Toggle Vehicle Repair',
  `god` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Player God Mode',
  `rtests` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Reactions Won',
  `maths` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Math Questions Answered',
  `arrests` bigint(6) NOT NULL DEFAULT '0' COMMENT 'Player''s Arrests',
  `takedowns` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'CnR Takedowns',
  `robberies` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'CnR Robberies',
  `probberies` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'CnR Player Robberies',
  `times_arrested` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'CnR Times Arrested',
  `cop_kills` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Cops Killed in CnR.',
  `speedo` tinyint(1) unsigned NOT NULL DEFAULT '1' COMMENT 'Speedo Meter',
  `killstreak` smallint(3) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Highest Killstreak',
  `active` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Online',
  `hideMSGs` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Hide Server Messages',
  `duels_off` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT 'Toggle Duel Invitations',
  `plate` varchar(15) NOT NULL DEFAULT '*' COMMENT 'Vehicle Plate',
  `time` tinyint(2) NOT NULL DEFAULT '-1' COMMENT 'Player Time',
  `weather` tinyint(2) NOT NULL DEFAULT '-1' COMMENT 'Player Weather',
  `description` varchar(40) NOT NULL DEFAULT 'None.' COMMENT 'Player Description',
  `country` varchar(30) NOT NULL DEFAULT '*' COMMENT 'Player Country',
  `namechange_date` int(12) NOT NULL DEFAULT '0' COMMENT 'Name Change Date',
  `v_expired` int(12) NOT NULL DEFAULT '0' COMMENT 'Premium Expiration Date',
  `Muted` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Mute Time',
  `Jailed` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Jail Time',
  `report_points` mediumint(6) unsigned NOT NULL DEFAULT '0' COMMENT 'Player Report Points',
  `house_id` smallint(4) NOT NULL DEFAULT '-1' COMMENT 'Player House ID',
  `gotpresent` int(12) NOT NULL DEFAULT '0' COMMENT 'Christmas Present',
  `togpms` tinyint(1) NOT NULL DEFAULT '0',
  `togevent` tinyint(1) NOT NULL DEFAULT '0',
  `hitsound` tinyint(1) NOT NULL DEFAULT '0',
  `cbugtime` int(11) NOT NULL DEFAULT '0',
  `togmsg` int(1) NOT NULL DEFAULT '1',
  `fstyle` int(2) NOT NULL DEFAULT '4',
  `passchanged` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'Password expiry, usually used for breaches.',
  `admOnTime` int(11) NOT NULL DEFAULT '0',
  `gSpawnX` float NOT NULL DEFAULT '0',
  `gSpawnY` float NOT NULL DEFAULT '0',
  `gSpawnZ` float NOT NULL DEFAULT '0',
  `pSpawnX` float NOT NULL DEFAULT '0.0',
  `pSpawnY` float NOT NULL DEFAULT '0.0',
  `pSpawnZ` float NOT NULL DEFAULT '0.0',
  `pSpawnA` float NOT NULL DEFAULT '0.0',
  `pmhidden` int(11) NOT NULL DEFAULT '0',
  `TogArmour` int(11) DEFAULT '0',
  `bschat` int(11) DEFAULT NULL,
  `JailedReason` varchar(50) DEFAULT NULL,
  `togcorty` int(11) DEFAULT NULL,
  `discord_id` varchar(29) DEFAULT NULL,
  `pubg_wins` int(5) NOT NULL DEFAULT '0' COMMENT 'PUBG Wins',
  `pubg_kills` int(5) NOT NULL DEFAULT '0' COMMENT 'PUBG Kills',
  `pubg_deaths` int(5) NOT NULL DEFAULT '0' COMMENT 'PUBG Deaths',
  `pubg_killpoints` int(5) NOT NULL DEFAULT '0' COMMENT 'PUBG Kill Points',
  `pubg_rankpoints` int(5) NOT NULL DEFAULT '0' COMMENT 'PUBG Rank Points',
  `Materials` int(5) NOT NULL DEFAULT '0' COMMENT 'Player Total Materials',
  `MaterialBanned` int(5) NOT NULL DEFAULT '0' COMMENT 'Material Banned',
  `TogTag` int(3) NOT NULL DEFAULT '0' COMMENT 'Toggle gTag',
  `LastTag` int(11) NOT NULL DEFAULT '1',
  PRIMARY KEY (`reg_id`),
  UNIQUE KEY `idx_name` (`name`),
  KEY `name` (`name`)
) ENGINE=MyISAM AUTO_INCREMENT=1234899 DEFAULT CHARSET=latin1 ROW_FORMAT=DYNAMIC COMMENT='Player Data Storage';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `racetimes`
--

DROP TABLE IF EXISTS `racetimes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `racetimes` (
  `raceid` smallint(3) NOT NULL AUTO_INCREMENT,
  `race` varchar(32) NOT NULL,
  `holder` varchar(24) NOT NULL DEFAULT 'NONE',
  `regid` bigint(10) NOT NULL DEFAULT '-1',
  `ms` mediumint(7) NOT NULL DEFAULT '0',
  `time` int(12) DEFAULT NULL,
  PRIMARY KEY (`raceid`),
  KEY `race` (`race`)
) ENGINE=MyISAM AUTO_INCREMENT=565 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `recover`
--

DROP TABLE IF EXISTS `recover`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `recover` (
  `RecoverKey` varchar(255) DEFAULT NULL,
  `Username` varchar(255) DEFAULT NULL,
  `IP` varchar(255) DEFAULT NULL,
  `Date` varchar(255) DEFAULT NULL,
  `E-Mail` varchar(255) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions` (
  `SessID` varchar(30) NOT NULL,
  `Username` text NOT NULL,
  `Password` text NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `soldhouses`
--

DROP TABLE IF EXISTS `soldhouses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `soldhouses` (
  `name` varchar(24) NOT NULL,
  `hID` mediumint(4) unsigned NOT NULL DEFAULT '0',
  `hbuyer` varchar(24) NOT NULL,
  `hprice` int(12) unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`name`)
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `task`
--

DROP TABLE IF EXISTS `task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `task` (
  `Name` varchar(24) NOT NULL DEFAULT '0',
  `TaskCompleted_0` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_1` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_2` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_3` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_4` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_5` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_6` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_7` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_8` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_9` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_10` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_11` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_12` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_13` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_14` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_15` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_16` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_17` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_18` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_19` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_20` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_21` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_22` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_23` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_24` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_25` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_26` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_27` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_28` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_29` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_30` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_31` int(3) NOT NULL DEFAULT '0',
  `TaskCompleted_32` int(3) NOT NULL DEFAULT '0',
  `TaskGiven_0` int(3) NOT NULL DEFAULT '0',
  `TaskAch_0` int(3) NOT NULL DEFAULT '0',
  `TaskCount_0` int(3) NOT NULL DEFAULT '0',
  `TaskNumber_0` int(3) NOT NULL DEFAULT '0',
  `TaskGiven_1` int(3) NOT NULL DEFAULT '0',
  `TaskAch_1` int(3) NOT NULL DEFAULT '0',
  `TaskCount_1` int(3) NOT NULL DEFAULT '0',
  `TaskNumber_1` int(3) NOT NULL DEFAULT '0',
  `TaskGiven_2` int(3) NOT NULL DEFAULT '0',
  `TaskAch_2` int(3) NOT NULL DEFAULT '0',
  `TaskCount_2` int(3) NOT NULL DEFAULT '0',
  `TaskNumber_2` int(3) NOT NULL DEFAULT '0',
  `TaskIssued` int(3) NOT NULL DEFAULT '-1'
) ENGINE=MyISAM DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `toys`
--

DROP TABLE IF EXISTS `toys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `toys` (
  `ID` mediumint(6) unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(24) NOT NULL,
  `Slot0_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot0_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot0_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_ZRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot0_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot1_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot1_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_ZRot` float(20,2) NOT NULL DEFAULT '0.00',
  `Slot1_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot1_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot2_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot2_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_ZRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot2_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot3_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot3_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_ZRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot3_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot4_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot4_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_ZRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot4_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_Model` mediumint(5) unsigned NOT NULL DEFAULT '0',
  `Slot5_Bone` smallint(2) unsigned NOT NULL DEFAULT '0',
  `Slot5_XPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_YPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_ZPos` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_XRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_YRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_ZRot` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_XScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_YScale` float(20,3) NOT NULL DEFAULT '0.000',
  `Slot5_ZScale` float(20,3) NOT NULL DEFAULT '0.000',
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM AUTO_INCREMENT=120733 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `vehicles`
--

DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vehicles` (
  `ID` mediumint(6) unsigned NOT NULL AUTO_INCREMENT,
  `Owner` varchar(24) NOT NULL,
  `Model` mediumint(6) NOT NULL,
  `Price` int(10) NOT NULL,
  `Locked` tinyint(1) NOT NULL DEFAULT '1',
  `PaintJob` smallint(3) NOT NULL DEFAULT '-1',
  `Color1` smallint(3) NOT NULL DEFAULT '0',
  `Color2` smallint(3) NOT NULL DEFAULT '0',
  `Plate` varchar(12) NOT NULL DEFAULT '*',
  `Mod1` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod2` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod3` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod4` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod5` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod6` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod7` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod8` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod9` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod10` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod11` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod12` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod13` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod14` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod15` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod16` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Mod17` smallint(5) unsigned NOT NULL DEFAULT '0',
  `Model_2` mediumint(6) NOT NULL DEFAULT '0',
  `Price_2` int(10) NOT NULL DEFAULT '0',
  `Paintjob_2` smallint(3) NOT NULL DEFAULT '-1',
  `Color1_2` smallint(3) NOT NULL DEFAULT '0',
  `Color2_2` smallint(3) NOT NULL DEFAULT '0',
  `Model_3` mediumint(5) NOT NULL DEFAULT '0',
  `Price_3` int(10) NOT NULL DEFAULT '0',
  `Paintjob_3` smallint(3) NOT NULL DEFAULT '-1',
  `Color1_3` smallint(3) NOT NULL DEFAULT '0',
  `Color2_3` smallint(3) NOT NULL DEFAULT '0',
  `VehicleCount` int(11) DEFAULT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=MyISAM AUTO_INCREMENT=8119 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `web_adminactivity`
--

DROP TABLE IF EXISTS `web_adminactivity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `web_adminactivity` (
  `reg_id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `time` varchar(20) NOT NULL,
  `week` int(11) NOT NULL,
  `year` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `web_groups_images`
--

DROP TABLE IF EXISTS `web_groups_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `web_groups_images` (
  `groupID` int(11) NOT NULL,
  `image_uri` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `web_news`
--

DROP TABLE IF EXISTS `web_news`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `web_news` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `posted_by` varchar(100) NOT NULL,
  `title` varchar(100) NOT NULL,
  `body` mediumtext NOT NULL,
  `date` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `web_test`
--

DROP TABLE IF EXISTS `web_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `web_test` (
  `name` varchar(30) NOT NULL,
  `page` varchar(100) NOT NULL,
  `ip` varchar(20) NOT NULL,
  `timestamp` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `web_weeklyhours`
--

DROP TABLE IF EXISTS `web_weeklyhours`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `web_weeklyhours` (
  `playerID` int(11) NOT NULL,
  `admin_name` varchar(40) NOT NULL,
  `admin_hours` varchar(40) NOT NULL,
  `year` int(11) NOT NULL,
  `week` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;


---
--- Table structure for table `ChallengeStats`
---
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
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--- inserting the interiors 
INSERT INTO `interiors` (`int_name`, `intx`, `inty`, `intz`, `inta`, `cpx`, `cpy`, `cpz`, `interior`, `value`) VALUES
('House_1',	235.341,	1189.18,	1080.26,	358.923,	235.294,	1186.68,	1080.26,	3,	250000),
('House_2',	228.793,	1114.04,	1080.99,	267.174,	226.296,	1114.17,	1080.99,	5,	500000),
('House_3',	295.246,	1475.16,	1080.26,	359.321,	295.217,	1472.66,	1080.26,	15,	200000),
('House_4',	2194.37,	-1204,	1049.02,	443.235,	2196.85,	-1204.29,	1049.02,	6,	100000),
('House_5',	140.179,	1369.19,	1083.86,	359.226,	140.28,	1365.92,	1083.85,	5,	10000000),
('House_6',	22.4868,	1406.05,	1084.43,	366.977,	22.7905,	1403.56,	1084.43,	5,	300000),
('House_7',	234.009,	1066.3,	1084.21,	363.144,	234.146,	1063.8,	1084.21,	6,	1500000),
('Club House',	963.037,	-53.3269,	1001.12,	452.077,	965.535,	-53.2363,	1001.12,	3,	500000),
('House_9',	2324.45,	-1145.28,	1050.71,	357.587,	2324.41,	-1149.54,	1050.71,	12,	7500000),
('House_10',	446.958,	1399.9,	1084.3,	364.252,	447.143,	1397.4,	1084.3,	2,	250000),
('Madd Doggs Mansion',	1263.73,	-785.244,	1091.91,	274.453,	1261.24,	-785.438,	1091.91,	5,	10000000),
('CJs House',	2496.57,	-1694.54,	1014.74,	191.634,	2496.06,	-1692.09,	1014.74,	3,	10000000),
('Ryders House',	2455.38,	-1704.14,	1013.51,	352.181,	2455.04,	-1706.62,	1013.51,	2,	800000),
('Strip Club',	1205.89,	-10.8427,	1000.92,	347.893,	1205.36,	-13.2871,	1000.92,	2,	2000000),
('Crack House',	319.138,	1117.16,	1083.88,	345.349,	318.505,	1114.74,	1083.88,	5,	250000),
('Custom Interior 1',	-720.377,	1948.84,	2.3159,	0.2214,	-720.437,	1945.76,	1.5159,	0,	8000000),
('Custom Interior 2',	1858.45,	-1708.88,	1720.87,	267.193,	1855.21,	-1709.08,	1720.07,	0,	8000000),
('Custom Interior 3',	280.075,	1852.22,	995.236,	270.119,	276.679,	1852.03,	994.236,	0,	8000000),
('Custom Interior 4',	-2161.86,	642.75,	1052.47,	92.5147,	-2158.57,	643.142,	1052.47,	1,	6000000),
('Beach House',	3580.91,	-2528.32,	5.2898,	259.753,	3577.66,	-2527.69,	5.2898,	0,	7000000),
('Custom Interior 5',	302.046,	1273.89,	1080.95,	181.479,	302.284,	1276.43,	1080.95,	0,	10000000),
('Custom Interior 6',	-118.786,	-352.277,	1294.99,	3.4652,	-118.678,	-355.575,	1294.94,	0,	25000000),
('Candys Bar',	935.133,	5.086,	1000.98,	200.019,	934.605,	8.0554,	1000.99,	3,	12000000),
('Custom Interior 7',	324.271,	-1581.52,	10.1469,	175.469,	324.263,	-1579.25,	10.1469,	0,	12000000),
('Fancy Interior',	-2132.14,	3222.19,	180.517,	180.517,	-2132.08,	3224.45,	180.517,	0,	7500000),
('Aqua Interior',	1963.5,	-854.156,	126.504,	90.209,	1967.9,	-854.286,	126.504,	0,	10000000),
('Trash Thugs Interior',	1862.47,	-2399.82,	2307.91,	3.834,	1862.47,	-2393.82,	2307.91,	0,	7500000);


/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2019-07-08 21:07:34
