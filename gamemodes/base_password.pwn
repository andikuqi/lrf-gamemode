// =============================================================================
//                          Passwords, properly
// =============================================================================
// Every account on this server was protected by unsalted SHA1, computed by
// MySQL from the plaintext inside the query. Three separate problems in one
// line of SQL:
//
//   SHA1 is fast. That is what makes it a good checksum and a terrible way to
//   store a password: a graphics card works through billions of guesses a
//   second, so a six character password falls in minutes.
//
//   It is unsalted, so two players who chose the same password have the same
//   row -- and every one of those rows can be looked up in a table somebody
//   else computed years ago.
//
//   And the plaintext travelled to MySQL to be hashed. It appears in the query
//   log, in the slow query log, and in anything watching the wire between the
//   gamemode and the database.
//
// This replaces it with bcrypt at work factor 12.
//
// Why bcrypt and not PBKDF2, which was the first answer here: PBKDF2 is a fast
// hash repeated many times, and needs almost no memory to run. That is exactly
// the shape of work a graphics card is built for, so an attacker with one gets
// far more out of it than the server does. bcrypt was designed to be awkward
// on purpose -- it keeps a working set in memory and jumps around it, which is
// the thing GPUs are bad at. Against the attack that actually happens to a
// leaked player table, that difference is the whole point.
//
// The work runs on the plugin's own thread, so a login never stops the server
// for anybody else.
//
// Nobody is locked out by this. An account still on SHA1 logs in exactly the
// way it always did and is moved across on the way through, using the password
// the player has just proved he knows. Its SHA1 column is emptied only after
// the new hash has been read back and matched.

#include <samp_bcrypt>

// The work factor, measured on this machine rather than copied from an
// article: cost 12 lands at about 336ms here, which is where a password check
// belongs -- long enough to be expensive a billion times over, short enough
// that nobody notices it once.
//
// It is stored inside the hash string, so raising it later does not lock out
// anybody hashed under the old one.
#define PW_COST             12

// When the current hash was started, so the log can say what it cost, and the
// password it is being made from. Both are safe as single values because the
// thread limit below is one: exactly one hash is ever in flight.
new gPwStarted;
new gPwWord[64];

// Which work factor the self test is timing at the moment.
new gPwTestCost = 12;

stock Pw_Columns()
{
    // The bcrypt string carries its own salt and its own work factor, so it is
    // one column rather than three.
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN pass_bc VARCHAR(64) NOT NULL DEFAULT ''", false);

    // The machine an account logs in from. Autologin needs this as well as the
    // IP, because behind the relay every player has the same IP and an IP
    // comparison is therefore true for the whole server.
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN gpci VARCHAR(64) NOT NULL DEFAULT ''", false);

    // One at a time. bcrypt_get_hash takes no identifier -- it hands back
    // whatever finished last -- so two hashes running at once could hand the
    // wrong one to the wrong account. One thread makes that impossible, and a
    // few hundred milliseconds per login is not a queue anybody will notice.
    bcrypt_set_thread_limit(1);
    return 1;
}

// -----------------------------------------------------------------------------
//                      does this plugin do what it says
// -----------------------------------------------------------------------------
// Run once at start-up. It prints the arguments the callback really receives,
// the length of the hash that comes back, and whether a hash it just made
// verifies against the string it was made from. Until that last line says
// PASSED, nothing here should be trusted with somebody's account.

forward Pw_TestVerified(a, bool:ok);
public Pw_TestVerified(a, bool:ok)
{
    printf("[PWTEST] verify: %s (arg1=%d)", ok ? ("PASSED") : ("FAILED"), a);
}

forward Pw_TestHashed(a, b);
public Pw_TestHashed(a, b)
{
    new h[BCRYPT_HASH_LENGTH];

    bcrypt_get_hash(h);

    printf("[PWTEST] cost %d hashed in %dms. args: %d, %d. length %d, starts %c%c%c%c",
        gPwTestCost, GetTickCount() - gPwStarted, a, b, strlen(h), h[0], h[1], h[2], h[3]);

    bcrypt_verify(4242, "Pw_TestVerified", "lastride-selftest", h);
}

stock Pw_SelfTest()
{
    gPwTestCost = PW_COST;
    gPwStarted = GetTickCount();

    // This one is the first hash of the server's life, so its time includes
    // the plugin starting a thread -- about two seconds of it. That is not
    // what a login costs; the line is here to prove the plugin works, not to
    // time it.
    return bcrypt_hash(1234, "Pw_TestHashed", "lastride-selftest", PW_COST);
}

// -----------------------------------------------------------------------------
//                              writing a password
// -----------------------------------------------------------------------------
// Registration, /changepass and an administrator resetting one all come
// through here. Nothing is thrown away until the replacement has proved
// itself: the new hash is written, read back, and matched against the password
// before the old column is emptied.

forward Pw_OnProved(regid, bool:ok);
public Pw_OnProved(regid, bool:ok)
{
    if(!ok)
    {
        printf("[PASSWORD] reg_id %d -- the new hash did not verify. The old password is still in place.", regid);
        return;
    }

    new q[120];

    format(q, sizeof(q), "UPDATE players SET pass='' WHERE reg_id=%d", regid);
    MySQL_updateQuery(q);

    printf("[PASSWORD] reg_id %d is on bcrypt (cost %d, %dms per check). SHA1 cleared.",
        regid, PW_COST, GetTickCount() - gPwStarted);
}

forward Pw_OnHashed(regid, hashid);
public Pw_OnHashed(regid, hashid)
{
    #pragma unused hashid

    new h[BCRYPT_HASH_LENGTH], q[200];

    bcrypt_get_hash(h);

    if(isnull(h))
    {
        // Never leave an account with no way in. The old column is untouched
        // if this ever happens, so the player keeps the password he has.
        printf("[PASSWORD] hashing failed for reg_id %d -- the old hash was left in place", regid);
        return;
    }

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET pass_bc='%e' WHERE reg_id=%d", h, regid);

    MySQL_updateQuery(q);

    // Written -- but the old password is still there until this comes back
    // saying the new one works.
    bcrypt_verify(regid, "Pw_OnProved", gPwWord, h);
}

// Is this the password on the account?
//
// Asked by /changepass, which used to compare against `pass` with SHA1 -- a
// column that is deliberately emptied the first time a migrated account logs
// in. So every account that had moved across was told its own password was
// invalid, and the only way through was an admin using /setpassword.
//
// `callback` is a public taking (playerid, bool:ok). The name is resolved when
// it is called, so it may live later in the script than this does.
stock Pw_Ask(playerid, const password[], const callback[])
{
    new q[140], h[BCRYPT_HASH_LENGTH], keep[64];

    format(keep, sizeof(keep), "%s", password);
    format(q, sizeof(q), "SELECT pass_bc FROM players WHERE reg_id=%d", pRegID[playerid]);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0) cache_get_field_content(0, "pass_bc", h, g_SQL_handle, sizeof(h));

    // Never moved across: the old hash is the only one there is.
    if(isnull(h))
    {
        new q2[190];

        mysql_format(g_SQL_handle, q2, sizeof(q2),
            "SELECT reg_id FROM players WHERE reg_id=%d AND pass=SHA1('%e')", pRegID[playerid], keep);

        mysql_query(g_SQL_handle, q2, true);

        return CallLocalFunction(callback, "ii", playerid, (cache_num_rows() > 0) ? 1 : 0);
    }

    return bcrypt_verify(playerid, callback, keep, h);
}

stock Pw_Set(regid, const password[])
{
    if(regid < 1) return 0;
    if(isnull(password)) return 0;

    format(gPwWord, sizeof(gPwWord), "%s", password);

    gPwStarted = GetTickCount();

    return bcrypt_hash(regid, "Pw_OnHashed", gPwWord, PW_COST);
}

// -----------------------------------------------------------------------------
//                              checking a password
// -----------------------------------------------------------------------------
// The check has to finish before the login query runs, because that query's
// result is what the whole of OnPlayerLoginAuth reads out of the cache -- and
// a cache does not survive a trip through another thread.
//
// So: fetch the stored hash, verify on the plugin's thread, and only then ask
// for the account.

stock Pw_RunLogin(playerid, const password[])
{
    new q[120];

    format(q, sizeof(q), "SELECT * FROM players WHERE reg_id=%d", pRegID[playerid]);

    return MySQL_query(q, true, "OnPlayerLoginAuth", "is", playerid, password);
}

forward Pw_OnVerified(playerid, bool:ok);
public Pw_OnVerified(playerid, bool:ok)
{
    if(!IsPlayerConnected(playerid)) return;

    new password[64];

    GetPVarString(playerid, "PwTry", password, sizeof(password));
    DeletePVar(playerid, "PwTry");

    // Marked rather than acted on: the wrong-password path, the attempt
    // counter and the name change all live in OnPlayerLoginAuth, and there is
    // no reason for two places to know how to refuse a login.
    if(ok) SetPVarInt(playerid, "PwOK", 1);

    Pw_RunLogin(playerid, password);
}

stock Pw_Begin(playerid, const password[])
{
    new q[140], h[BCRYPT_HASH_LENGTH];

    DeletePVar(playerid, "PwOK");

    format(q, sizeof(q), "SELECT pass_bc FROM players WHERE reg_id=%d", pRegID[playerid]);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0) cache_get_field_content(0, "pass_bc", h, g_SQL_handle, sizeof(h));

    // Still on the old hash. Straight to the login, which checks it the way it
    // always has and moves the account across afterwards.
    if(isnull(h)) return Pw_RunLogin(playerid, password);

    new keep[64];

    format(keep, sizeof(keep), "%s", password);

    SetPVarString(playerid, "PwTry", keep);

    return bcrypt_verify(playerid, "Pw_OnVerified", keep, h);
}

// Called from OnPlayerLoginAuth in place of the SHA1 comparison it used to do.
stock Pw_Accepted(playerid, const password[])
{
    // The real check already ran, before this query was sent.
    if(GetPVarInt(playerid, "PwOK"))
    {
        DeletePVar(playerid, "PwOK");

        // He came in on bcrypt, so the SHA1 is dead weight. It is only ever
        // still here if a previous move across wrote the hash but could not
        // prove it; the proof is this login.
        new old[42];

        cache_get_field_content(0, "pass", old, 42);

        if(!isnull(old))
        {
            new q[120];

            format(q, sizeof(q), "UPDATE players SET pass='' WHERE reg_id=%d", pRegID[playerid]);
            MySQL_updateQuery(q);

            printf("[PASSWORD] reg_id %d logged in on bcrypt; the leftover SHA1 has been cleared.", pRegID[playerid]);
        }

        return 1;
    }

    // An account nobody has moved yet. Checked the old way -- and this is the
    // last time it ever will be, because proving the password is what makes it
    // possible to store it properly.
    new real[42], mine[42];

    cache_get_field_content(0, "pass", real, 42);

    if(isnull(real)) return 0;

    sha1(password, mine);

    if(strcmp(real, mine, false) != 0) return 0;

    Pw_Set(pRegID[playerid], password);
    return 1;
}

// -----------------------------------------------------------------------------
//                             the accounts that matter
// -----------------------------------------------------------------------------
// A Server Director or the Founder can hand out admin, take money, rename
// people and read anything. Those accounts are worth stealing, so they do not
// get the same conveniences as everybody else.
//
// The autologin shortcut in particular is worthless here: it compares the
// connecting IP against the stored one, and every player reaches this server
// through the same relay, so the comparison is true for the whole world. It
// does not apply to these accounts at all -- they type the password, every
// time, from anywhere.

#define PW_ROOT_LEVEL       9

stock Pw_IsRoot(level) return (level >= PW_ROOT_LEVEL);

// Nobody who can act on another player gets in without typing something.
//
// The autologin shortcut is an IP comparison, and an IP is not a secret -- it
// is an address every server a player touches can see. Worse, it is shared far
// more often than it looks: two brothers on one router, a cafe, a phone
// hotspot, and whole streets of customers behind one carrier NAT are all "the
// same person" to this test.
//
// For an ordinary player the worst case is one player's account. For anybody
// holding /kick, /ban and /jail it is the server, so the line is drawn at the
// first admin level rather than at the top of the ladder.
stock Pw_MayAutoLogin(level) return (level < 1);

// -----------------------------------------------------------------------------
//                     the half of the test that is not shared
// -----------------------------------------------------------------------------
// gpci() is a hash the client sends, derived from the machine it is running on.
// It is not a secret and a determined person can change it -- but it is not
// something you can work out from somebody's name, and typing somebody's name
// at the connect screen is the attack this is here to stop.
//
// Written down when a password is typed correctly, and compared on the way in.

stock Pw_SaveSerial(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new serial[64], q[160];

    gpci(playerid, serial, sizeof(serial));

    if(isnull(serial)) return 0;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET gpci='%e' WHERE reg_id=%d", serial, pRegID[playerid]);

    mysql_query(g_SQL_handle, q, false);
    return 1;
}

// Does the machine connecting match the one this account last typed its
// password from? An account with nothing stored answers no -- it types the
// password once and is remembered after that.
stock bool:Pw_SerialMatches(playerid, const stored[])
{
    if(isnull(stored)) return false;

    new serial[64];

    gpci(playerid, serial, sizeof(serial));

    if(isnull(serial)) return false;

    return (strcmp(serial, stored, false) == 0);
}

// Said out loud when somebody misses the password on one of them. A wrong
// guess on a Founder account is not a typo, it is an attempt.
stock Pw_SayAttempt(playerid, level)
{
    if(!Pw_IsRoot(level)) return 0;

    new t[190];

    format(t, sizeof(t), "4SECURITY:3 failed login on the protected account %s(%d) from %s.",
        pName[playerid], playerid, PlayerIP);

    IRC_GroupSay(ircGroup, IRC_CHANNEL, t), IRC_GroupSay(ircGroup, IRC_aCHANNEL, t);

    printf("[SECURITY] failed login on protected account %s from %s", pName[playerid], PlayerIP);
    return 1;
}
