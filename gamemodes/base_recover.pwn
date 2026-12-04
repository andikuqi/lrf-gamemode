// =============================================================================
//                      An email, and a way back in without it
// =============================================================================
// A man who forgets his password currently loses everything he has: the hours,
// the money, the houses, the VIP. There is no way back, because the server has
// never known anything about him except a name and a hash.
//
// So registration asks for an email first. It is not verified -- a new player
// who cannot play until he has opened his inbox is a player who does not come
// back -- and a wrong address only costs the man who typed it. Nearly everyone
// types the real one.
//
// Sending is deliberately not done from here. The gamemode writes a row and a
// six digit code into pw_reset and stops. What carries it to an inbox is a
// script outside the server, so that the day the domain's mail settings change
// nothing in the gamemode has to be recompiled -- and so that until that is
// arranged, staff can read the code out of the table and hand it over, which
// makes the whole thing work from the first day rather than the day the mail
// does.

// Five minutes. It was thirty, which is a long time for a key to somebody's
// account to be lying in an inbox. The relay collects twice a minute so that
// little of the five is spent waiting for the post.
#define REC_CODE_LIFE       300     // seconds a code is good for -- 5 minutes
#define REC_MAX_OPEN        3       // requests per account before it waits
#define REC_EMAIL_DIALOG    9720
#define REC_FORGOT_DIALOG   9721
#define REC_CODE_DIALOG     9722
#define REC_NEWPW_DIALOG    9723

// -----------------------------------------------------------------------------
//                              is that an email
// -----------------------------------------------------------------------------
// Not a specification, and not trying to be. It is looking for the shape of an
// address so that a man who types his name by mistake is told; anything past
// that is the mail server's job, and it is better at it.
stock bool:Rec_LooksLikeEmail(const addr[])
{
    // Not "period" for the sake of it: server_colors.pwn carries
    // #define dot "{F2F853}- {F0F0F0}", the bullet used all over the dialogs.
    // A local called dot expands into that string mid-declaration and pawncc
    // segfaults rather than reporting anything, which costs an evening every
    // time somebody forgets.
    new at = -1, period = -1, n = strlen(addr);

    if(n < 6 || n > 60) return false;

    for(new i = 0; i < n; i++)
    {
        // Printable, and no spaces.
        if(addr[i] <= 32 || addr[i] > 126) return false;

        // 39 is a quote, 34 a double quote, 92 a backslash. All three are
        // legal in an address, none of them are ever really in one, and they
        // are the shape that makes an escaping mistake expensive later.
        if(addr[i] == 39 || addr[i] == 34 || addr[i] == 92) return false;

        if(addr[i] == 64)                   // @
        {
            if(at != -1) return false;      // only one
            at = i;
        }
        else if(addr[i] == 46 && at != -1) period = i;
    }

    if(at < 1) return false;                // something before the @
    if(period < at + 2) return false;       // and a dot somewhere after it
    if(period > n - 3) return false;        // with at least two letters past it

    return true;
}

stock Rec_Columns()
{
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN email VARCHAR(64) NOT NULL DEFAULT ''", false);

    // One row per request. `sent` is what the mailer outside sets once it has
    // handed the message over, so a request is never delivered twice and a
    // backlog is visible as rows that never got stamped.
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS pw_reset ( \
            id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, \
            reg_id INT NOT NULL, \
            name VARCHAR(24) NOT NULL DEFAULT '', \
            email VARCHAR(64) NOT NULL DEFAULT '', \
            code VARCHAR(8) NOT NULL DEFAULT '', \
            made INT NOT NULL DEFAULT 0, \
            used INT NOT NULL DEFAULT 0, \
            sent INT NOT NULL DEFAULT 0, \
            INDEX(reg_id), INDEX(sent) \
        )", false);

    // A table made before this carries code VARCHAR(8), which a password does
    // not fit in. CREATE TABLE IF NOT EXISTS will not widen it, so this does.
    mysql_query(g_SQL_handle,
        "ALTER TABLE pw_reset MODIFY code VARCHAR(64) NOT NULL DEFAULT ''", false);

    return 1;
}

// -----------------------------------------------------------------------------
//                              the login box
// -----------------------------------------------------------------------------
// Six places raised this box, each with the same paragraph typed out again. It
// is one function now, which is the only way to be certain the second button is
// on all six rather than on whichever one somebody remembered.
stock ShowLoginDialogWhy(playerid, const why[])
{
    new line[600];

    format(line, sizeof(line),
        ""LRF_TITLE_E", "YELLOW_E"%s\n\n%s"RED_E"This account is registered.\n"WHITE_E"Enter your password below to login\n\n"RED_E"Note:\n- "WHITE_E"You will not be able to spawn until you login.\n"RED_E"- "WHITE_E"If this is not your account please quit and change your name.",
        pName[playerid], why);

    return ShowPlayerDialog(playerid, 5, DIALOG_STYLE_PASSWORD,
        ""LB_E"Login", line, "Login", "Forgot");
}

stock ShowLoginDialog(playerid) return ShowLoginDialogWhy(playerid, "");

// -----------------------------------------------------------------------------
//                          the email at registration
// -----------------------------------------------------------------------------
// This runs before the password dialog rather than replacing it: the password
// step is where the account is actually made, and leaving that path exactly as
// it was is why registration cannot break here.

stock Rec_AskEmail(playerid, const why[] = "")
{
    new line[600];

    format(line, sizeof(line),
        ""LRF_TITLE_E", "YELLOW_E"%s\n\n%s"WHITE_E"Enter your email address to begin.\n\n"GREY_E"It is the only way back into this account if you\n"GREY_E"forget your password. It is not shown to anybody\n"GREY_E"and it is never used for anything else.\n\n"RED_E"Note:\n- "WHITE_E"A wrong address cannot be recovered from later.\n"RED_E"- "WHITE_E"Your password comes next.",
        pName[playerid], why);

    ShowPlayerDialog(playerid, REC_EMAIL_DIALOG, DIALOG_STYLE_INPUT,
        ""LB2_E"Register your account", line, "Next", "Continue");
    return 1;
}

// Is that address already on somebody's account?
//
// It has to be, or the whole arrangement is worthless: the day a man writes in
// saying he has lost everything, the address has to name exactly one account.
// A blocking read of one row, once, while somebody registers.
stock bool:Rec_EmailTaken(const addr[], skipreg = 0)
{
    new q[200];

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT reg_id FROM players WHERE email='%e' AND reg_id<>%d LIMIT 1", addr, skipreg);

    mysql_query(g_SQL_handle, q, true);

    return (cache_num_rows() > 0);
}

// Written once the account exists and has a reg_id. Called from OnPlayerRegister.
stock Rec_SaveRegEmail(playerid)
{
    new mail[64], q[200];

    if(GetPVarType(playerid, "RegEmail") == PLAYER_VARTYPE_NONE) return 0;

    GetPVarString(playerid, "RegEmail", mail, sizeof(mail));
    DeletePVar(playerid, "RegEmail");

    if(!Rec_LooksLikeEmail(mail)) return 0;
    if(pRegID[playerid] < 1) return 0;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET email='%e' WHERE reg_id=%d", mail, pRegID[playerid]);

    MySQL_updateQuery(q);
    return 1;
}

// -----------------------------------------------------------------------------
//                              forgot password
// -----------------------------------------------------------------------------

stock Rec_Code(out[], size)
{
    // Six digits, never starting with a zero, so it reads and is typed back as
    // six characters every time.
    format(out, size, "%d", 100000 + random(900000));
    return 1;
}

// Everything the request needs is known here except whether the account has an
// address, and that is a blocking read of one row at start of a rare action.
// A password somebody can read off a screen and type back in. No letters or
// digits that look like each other, because this is going to be copied by hand
// from a phone.
stock Rec_MakeWord(out[], len)
{
    new const pool[] = "abcdefghjkmnpqrstuvwxyz23456789";
    new n = strlen(pool);

    for(new i = 0; i < len - 1; i++) out[i] = pool[random(n)];

    out[len - 1] = EOS;
    return 1;
}

// Forgot, the whole of it: a new password on the account and an email carrying
// it. What reaches the inbox is mailrelay.py's job; this writes the row.
//
// The account keeps nothing of the old password. That is the trade Void chose
// over a code: simpler for the man who forgot, and it means anybody who knows
// his name can take his password off him until he reads his email. The rate
// limit below is what keeps that from being worth doing.
stock Rec_MailNewPassword(playerid)
{
    new q[400], mail[64], name[MAX_PLAYER_NAME], regid;

    GetPlayerName(playerid, name, sizeof(name));

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT reg_id,email FROM players WHERE name='%e' LIMIT 1", name);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() == 0) return -1;        // no such account

    regid = cache_get_field_content_int(0, "reg_id");
    cache_get_field_content(0, "email", mail, g_SQL_handle, sizeof(mail));

    if(!Rec_LooksLikeEmail(mail)) return -2;    // nothing to send it to

    // Three in half an hour, per account. Without this, one name is enough to
    // lock somebody out of his own account all evening.
    format(q, sizeof(q),
        "SELECT COUNT(*) AS n FROM pw_reset WHERE reg_id=%d AND used=0 AND made>%d",
        regid, gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0 && cache_get_field_content_int(0, "n") >= REC_MAX_OPEN)
        return -3;

    new word[12];

    Rec_MakeWord(word, sizeof(word));

    // Written both ways, exactly as /setpassword does it: the old column for
    // anything still reading it, and Pw_Set for the hash that actually counts.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET pass=SHA1('%e'), passchanged=1, pass_bc='' WHERE reg_id=%d",
        word, regid);

    mysql_query(g_SQL_handle, q, false);

    Pw_Set(regid, word);

    // The row mailrelay is waiting for.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO pw_reset (reg_id,name,email,code,made) VALUES (%d,'%e','%e','%e',%d)",
        regid, name, mail, word, gettime());

    mysql_query(g_SQL_handle, q, false);

    printf("[RECOVER] %s (reg_id %d) asked for a new password; it is queued for %s.",
        name, regid, mail);

    return 1;
}

stock Rec_Request(playerid)
{
    new q[400], mail[64], name[MAX_PLAYER_NAME], regid = 0, code[8], t[200];

    GetPlayerName(playerid, name, sizeof(name));

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT reg_id,email FROM players WHERE name='%e' LIMIT 1", name);

    mysql_query(g_SQL_handle, q, true);

    // 0 on every refusal, so the caller can tell. Error() answers 1 whatever
    // it is told, which made success and failure the same value here.
    if(cache_num_rows() == 0)
    {
        Error(playerid, "There is no account by that name.");
        return 0;
    }

    regid = cache_get_field_content_int(0, "reg_id");
    cache_get_field_content(0, "email", mail, g_SQL_handle, sizeof(mail));

    if(!Rec_LooksLikeEmail(mail))
    {
        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"This account has no email on it. "GREY_E"It was made before we asked for one.");

        SendClientMessage(playerid, COLOR_GREY,
            ""GREY_E"Ask a "WHITE_E"Server Manager"GREY_E" on Discord to reset it -- they can see who you are.");

        return 0;
    }

    // Three open requests is somebody guessing rather than somebody forgetful.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM pw_reset WHERE reg_id=%d AND used=0 AND made>%d",
        regid, gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0 && cache_get_field_content_int(0, "n") >= REC_MAX_OPEN)
    {
        Error(playerid, "You have asked for that a few times already. Wait half an hour.");
        return 0;
    }

    Rec_Code(code, sizeof(code));

    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO pw_reset (reg_id,name,email,code,made) VALUES (%d,'%e','%e','%e',%d)",
        regid, name, mail, code, gettime());

    MySQL_updateQuery(q);

    // Enough of the address to recognise, not enough to be worth reading over
    // somebody's shoulder: the first two characters and the domain.
    new shown[64];

    format(shown, sizeof(shown), "%c%c*****%s", mail[0], mail[1], mail[strfind(mail, "@")]);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"A six digit code is on its way to "YELLOW_E"%s"WHITE_E".", shown);
    SendClientMessage(playerid, COLOR_GREY, t);

    SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"Type "WHITE_E"/resetpass <code> <new password>"GREY_E" when it arrives. It lasts 5 minutes.");

    // In the log, because until the mailer is connected this is how a code
    // reaches a player at all -- and after it is connected, this is how a
    // report of "it never came" gets answered.
    printf("[RESET] %s (reg %d) asked for a code -> %s", name, regid, mail);

    return 1;
}

CMD:forgotpassword(playerid) return Rec_Request(playerid);
CMD:forgotpass(playerid) return Rec_Request(playerid);

// -----------------------------------------------------------------------------
//                     the two panels, and the work behind them
// -----------------------------------------------------------------------------
// A player at the login box is not logged in, and the server refuses commands
// to anybody who is not -- so /resetpass could never be reached by the person
// who needs it. These are the same steps with nothing to type but the answers.

// Is this code his, unspent, and still inside the half hour? Asked without
// spending it, so a mistyped code costs nothing.
stock Rec_CodeOk(playerid, const code[])
{
    new q[300], name[MAX_PLAYER_NAME];

    GetPlayerName(playerid, name, sizeof(name));

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT id FROM pw_reset WHERE code='%e' AND name='%e' AND used=0 AND made>%d LIMIT 1",
        code, name, gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    return (cache_num_rows() > 0) ? (1) : (0);
}

stock Rec_AskCode(playerid, const why[] = "")
{
    new t[460];

    format(t, sizeof(t), "%s"WHITE_E"Type the six digit code from your email.\n\n"GREY_E"It lasts 5 minutes.\n"GREY_E"Your old password still works until you finish this.", why);

    return ShowPlayerDialog(playerid, REC_CODE_DIALOG, DIALOG_STYLE_INPUT,
        ""LB_E"Password recovery", t, "Next", "Back");
}

stock Rec_AskNewPass(playerid, const why[] = "")
{
    new t[460];

    format(t, sizeof(t), "%s"WHITE_E"Choose a new password.\n\n"GREY_E"Between 4 and 28 characters.\n"GREY_E"Nobody can read it afterwards, so pick one you will remember.", why);

    return ShowPlayerDialog(playerid, REC_NEWPW_DIALOG, DIALOG_STYLE_PASSWORD,
        ""LB_E"Password recovery", t, "Save", "Back");
}

// Spends the code and sets the password. The order matters: the code is spent
// first, so if anything below it fails the code is still gone rather than
// still usable.
stock Rec_UseCode(playerid, const code[], const pass[])
{
    new q[300], name[MAX_PLAYER_NAME], regid = 0, rowid = 0;

    GetPlayerName(playerid, name, sizeof(name));

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT id,reg_id FROM pw_reset WHERE code='%e' AND name='%e' AND used=0 AND made>%d LIMIT 1",
        code, name, gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() == 0) return 0;

    rowid = cache_get_field_content_int(0, "id");
    regid = cache_get_field_content_int(0, "reg_id");

    format(q, sizeof(q), "UPDATE pw_reset SET used=%d WHERE id=%d", gettime(), rowid);
    MySQL_updateQuery(q);

    // Every other open code for this account goes too: he has proved himself
    // once and the rest are paper lying about.
    format(q, sizeof(q), "UPDATE pw_reset SET used=%d WHERE reg_id=%d AND used=0", gettime(), regid);
    MySQL_updateQuery(q);

    Pw_Set(regid, pass);

    printf("[RESET] %s (reg %d) used a code and set a new password.", name, regid);

    return 1;
}

CMD:resetpass(playerid, params[])
{
    new code[8], pass[32], q[300], regid = 0, rowid = 0;

    if(sscanf(params, "s[8]s[32]", code, pass))
        return Usage(playerid, "/resetpass <code> <new password>  -  the code from your email");

    if(strlen(pass) < 4 || strlen(pass) > 28)
        return Error(playerid, "The new password must be between 4 and 64 characters.");

    new name[MAX_PLAYER_NAME];

    GetPlayerName(playerid, name, sizeof(name));

    // The name has to match as well as the code. A code on its own would let
    // anybody who saw one over a shoulder take the account it belongs to.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT id,reg_id FROM pw_reset WHERE code='%e' AND name='%e' AND used=0 AND made>%d LIMIT 1",
        code, name, gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() == 0)
        return Error(playerid, "That code is wrong, used already, or older than 5 minutes.");

    rowid = cache_get_field_content_int(0, "id");
    regid = cache_get_field_content_int(0, "reg_id");

    // Spent before the new password is set, not after. If anything below fails
    // the code is still gone, which is the safe way round.
    format(q, sizeof(q), "UPDATE pw_reset SET used=%d WHERE id=%d", gettime(), rowid);
    MySQL_updateQuery(q);

    // Every other open code for this account goes too: he has proved himself
    // once and the others are now just paper lying about.
    format(q, sizeof(q), "UPDATE pw_reset SET used=%d WHERE reg_id=%d AND used=0", gettime(), regid);
    MySQL_updateQuery(q);

    Pw_Set(regid, pass);

    SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "GREEN_E"Password changed. "GREY_E"Log in with the new one.");

    printf("[RESET] %s (reg %d) used a code and set a new password.", name, regid);

    return 1;
}

// -----------------------------------------------------------------------------
//                          adding one to an old account
// -----------------------------------------------------------------------------
// The same thing under the name Void asked for. Both stay: people who have
// been told one of them should not find the other missing.
CMD:addemail(playerid, params[]) return cmd_setemail(playerid, params);
CMD:myemail2(playerid) return cmd_myemail(playerid);

CMD:setemail(playerid, params[])
{
    new mail[64], q[220];

    if(pLogged[playerid] == false) return Error(playerid, "Log in first.");
    if(pRegID[playerid] < 1) return Error(playerid, "This account is not registered.");

    if(sscanf(params, "s[64]", mail))
        return Usage(playerid, "/setemail <your email>  -  the only way back if you forget your password");

    if(!Rec_LooksLikeEmail(mail))
        return Error(playerid, "That does not look like an email address.");

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET email='%e' WHERE reg_id=%d", mail, pRegID[playerid]);

    MySQL_updateQuery(q);

    new t[180];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Email saved. "GREY_E"If you forget your password, "WHITE_E"/forgotpassword"GREY_E" sends a code to it.");

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[RESET] %s (reg %d) set an email.", pName[playerid], pRegID[playerid]);

    return 1;
}

CMD:myemail(playerid)
{
    new q[160], mail[64];

    if(pRegID[playerid] < 1) return Error(playerid, "This account is not registered.");

    format(q, sizeof(q), "SELECT email FROM players WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0) cache_get_field_content(0, "email", mail, g_SQL_handle, sizeof(mail));

    if(!Rec_LooksLikeEmail(mail))
        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"No email on this account. "GREY_E"Add one with "WHITE_E"/setemail"GREY_E".");

    new t[150];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Your email is "YELLOW_E"%s"WHITE_E". "GREY_E"Change it with /setemail.", mail);

    return SendClientMessage(playerid, COLOR_GREY, t);
}

// -----------------------------------------------------------------------------
//                                  staff
// -----------------------------------------------------------------------------
// Until the mail is connected this is the whole delivery mechanism, and after
// it is connected it is what answers "I never got it".
CMD:resetcodes(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new q[300], list[1400], row[190];

    format(q, sizeof(q),
        "SELECT name,email,code,made,sent FROM pw_reset WHERE used=0 AND made>%d ORDER BY made DESC LIMIT 12",
        gettime() - REC_CODE_LIFE);

    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    if(rows == 0) return Error(playerid, "No codes are waiting.");

    strcat(list, ""GREY_E"Player\tCode\tLeft\tSent\n");

    for(new i = 0; i < rows; i++)
    {
        new nm[MAX_PLAYER_NAME], cd[8], made, sent;

        cache_get_field_content(i, "name", nm, g_SQL_handle, sizeof(nm));
        cache_get_field_content(i, "code", cd, g_SQL_handle, sizeof(cd));

        made = cache_get_field_content_int(i, "made");
        sent = cache_get_field_content_int(i, "sent");

        format(row, sizeof(row), ""WHITE_E"%s\t"YELLOW_E"%s\t"GREY_E"%d min\t%s\n",
            nm, cd, (REC_CODE_LIFE - (gettime() - made)) / 60,
            sent ? (""GREEN_E"yes") : (""RED_E"no"));

        strcat(list, row);
    }

    strcat(list, "\n"GREY_E"Sent 'no' means the mailer has not picked it up. Read the code\n");
    strcat(list, ""GREY_E"out to the player yourself if it has been sitting there.");

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Password reset codes", list, "Close", "");
    return 1;
}
