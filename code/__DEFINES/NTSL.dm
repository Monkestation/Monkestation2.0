#define SERVER_LOG_STORAGE_MAX 400 // Number of chat logs the telecomms servers will store before they start deleting the older ones.
#define TELECOMMS_SCAN_RANGE 25 // The range at which the telecomms computers can scan for telecomm servers.

#define TCOMMS_LUA_COMPILE_LIMIT_MS 50
#define TCOMMS_LUA_EXEC_LIMIT_MS 5
#define TCOMMS_LUA_MEMORY_LIMIT (2 * 1024 * 1024)
#define TCOMMS_LUA_MAX_BROADCASTS_PER_SIGNAL 3
#define TCOMMS_LUA_MAX_RUNTIME_LOGS 50
#define TCOMMS_LUA_MAX_MEM_VARS 500
#define TCOMMS_LUA_MAX_SOURCE_LEN 96
