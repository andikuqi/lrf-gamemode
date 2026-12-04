# Last Ride Freeroam

**Last Ride Freeroam (LRF) was retired on 25 November 2026.**

LRF will always love you, and see you soon in the next surprise.

---

## The story

It started in 2012, when I was just another player on xSF (xTreme Stunt
Freeroam). Years later, denNorske released the xSF gamemode as open source,
and that release became the base I built LRF on in 2024.

LRF grew from there: Cops and Robbers across four cities, gang zone wars,
houses and the Dream Tower apartments, VIP, server-sided damage, an admin
panel, and many smaller systems. All of it was written on top of the
foundation denNorske and the xSF team left behind.

## Credits

- **denNorske and the xSF team**, for xSF itself and for releasing its
  gamemode to everyone. Without that base, LRF would not exist. The original
  release is at https://git.ducky.rocks/denNorske/xsf-official-gamemode.
- **Every player who joined LRF, from every part of the world.** You were
  the server. Thank you for every round, every chase and every night online.

## About this repository

This is the LRF gamemode as it stood when the server closed. It is kept as an
archive. No support is given, and the server will not come back from this
code.

What is **not** here:

- Player data. No database contents, accounts or IP addresses are included.
- Secrets. `server.cfg` and `gamemodes/base/server/server_secrets.pwn` are not
  tracked. Copy `server.cfg.example` and `server_secrets.example.pwn` and fill
  them in to run it yourself.

Player passwords are hashed with bcrypt. The SHA1 warning in the original xSF
release does not apply to this code.

## License

MIT. See [LICENSE](LICENSE). The original xSF code stays under denNorske's
copyright notice, as the MIT license requires. The xSF name is not to be used
as a server name.
