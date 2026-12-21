namespace proc_pidfile;
import std;
import .internal.proc_pidfile_core;

struct PidFile {
    locked:      bool = false,
    owner_pid:   i64  = 0,
    owner_alive: bool = false,
    claims:      i64  = 0,
}

inline fn pidfile_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid pid"; }
    if rc == 2 { return "pidfile held by live process"; }
    return "not current pidfile owner";
}

inline fn claim_pid(pf: PidFile&, pid: i64) -> i64 {
    if !proc_pidfile_core::valid_pid(pid) {
        return 1;
    }
    if pf.locked && pf.owner_alive && pf.owner_pid != pid {
        return 2;
    }
    pf.locked = true;
    pf.owner_pid = pid;
    pf.owner_alive = true;
    pf.claims += 1;
    return 0;
}

inline fn mark_owner_dead(pf: PidFile&) {
    pf.owner_alive = false;
}

inline fn release_pid(pf: PidFile&, pid: i64) -> i64 {
    if !pf.locked || pf.owner_pid != pid { return 3; }
    pf.locked = false;
    pf.owner_pid = 0;
    pf.owner_alive = false;
    return 0;
}
