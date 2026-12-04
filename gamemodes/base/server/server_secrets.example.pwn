// =============================================================================
//                    Database credentials -- the example
// =============================================================================
// Copy this to server_secrets.pwn and fill it in. That file is ignored by
// git; this one is the record of what it has to contain.
//
// Copy server_secrets.example.pwn over this one on a new machine and fill it
// in. If it is missing the build stops here, which is the intended behaviour:
// better a loud compile error than a server that runs and cannot reach its
// own database.

#if TEST_SERVER == 0 //production, main server (where players join)
	#define MYSQL_HOST "CHANGE_ME" //if on same server, "localhost" is used here.
	#define MYSQL_USER "CHANGE_ME" //mysql user - DO NOT USE ROOT!!!! (Make a user that does not have access to f.ex "DROP")
	#define MYSQL_PASS "CHANGE_ME" //mysql password
	#define MYSQL_DB   "CHANGE_ME" //mysql database name
#elseif TEST_SERVER == 1 //test server on host
	#define MYSQL_HOST "CHANGE_ME" 
	#define MYSQL_USER "CHANGE_ME"  
	#define MYSQL_PASS "CHANGE_ME" 
	#define MYSQL_DB   "CHANGE_ME" 
#elseif TEST_SERVER == 2 //test server locally..
	#define MYSQL_HOST "CHANGE_ME" 
	#define MYSQL_USER "CHANGE_ME"  
	#define MYSQL_PASS "CHANGE_ME" 
	#define MYSQL_DB   "CHANGE_ME" 
#endif
