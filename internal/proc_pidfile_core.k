namespace proc_pidfile_core;
import std;

inline fn valid_pid(pid: i64) -> bool {
    return pid > 0 && pid <= 4194304;
}
