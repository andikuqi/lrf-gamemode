# xSF official gamemode

This is the public release of xSF gamemode, which was hosted under www.xsfserver.com.
It is released under the MIT license, please read the license before you continue.

## How to use
- xSF has always been built to run on a Linux environment. The repository is not up to date with Windows plugins, however the Linux (Debian 8) plugins from the production server has been included in the `plugins` folder in the repo. We recommend you running Debian 7 --> to avoid UDP packet issues due to kernel issues on Ubuntu distros. If you run Windows based host OS's, there is no guarantee it works, but it should not be a problem.
- Insert mysql and IRC information as you wish and need in `gamemodes/xSF/server/server_config.inc` (Passwords, IP's and usernames along with channels, bot names and channel names)
- change the rcon password in `server.cfg` --> and don't forget to change the URL for website, etc.
- The current `server.cfg` is identical to how the production server used plugins, etc.
- The `database_structure.sql` file contains all the tables (except for a few from build 60's update, as I forgot to dump the data before the host expired..). Keep an eye in the `mysql_log.txt`, it is related to group structures and a few other minor things. Report back so I can have this fixed.
- Replace "CHANGEME"  with your server name. (Find and replace all is useful for this)


## Other
- If you find bugs or issues, you can still report them here, and I can patch these issues as they appear.
- All instances of the word "xsf" has been removed and replaced with "CHANGEME". Do not use xSF's name. 
- The gamemode and server scripts are very unoptimised and may or may not look terrible to you. It was true pain to work with it sometimes, as it does require quite some work to work optimally. There are also several types of identation in the code, as there has been around 10 developers working on the code up through the years.
- contact me by making an issue in this repository.
- player data is not included in this release, due to privacy reasons.

## Credits
Big shoutout to all previous developers in this project. xSF was a big server around 2013-2016, and had worse periods after until it closed 5th of May 2019. xSF belongs to me (denNorske) and is now publicly released for SA-MP and open.mp. 
 