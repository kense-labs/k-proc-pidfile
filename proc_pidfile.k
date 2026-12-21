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

inline fn is_locked(pf: PidFile&) -> bool {
    return pf.locked;
}

inline fn is_stale(pf: PidFile&) -> bool {
    return pf.locked && !pf.owner_alive;
}

inline fn is_owner(pf: PidFile&, pid: i64) -> bool {
    return pf.locked && pf.owner_pid == pid;
}

inline fn parse_pid(text: const u8[:]) -> i64 {
    var i: i64 = 0;
    let n = text.len;
    while i < n && (text[i] == 32 || text[i] == 9 || text[i] == 10 || text[i] == 13) { i += 1; }
    var end = n;
    while end > i && (text[end - 1] == 32 || text[end - 1] == 9 || text[end - 1] == 10 || text[end - 1] == 13) { end -= 1; }
    if i >= end || (end - i) > 18 { return -1; }
    var v: i64 = 0;
    for j in i..end {
        let c = text[j];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48);
    }
    if v <= 0 { return -1; }
    return v;
}

inline fn format_pid(pid: i64, out: u8[>..]&) -> i64 {
    if !proc_pidfile_core::valid_pid(pid) { return 1; }
    var tmp: u8[24] = [0; 24];
    var len: i64 = 0;
    var x = pid;
    while x > 0 {
        tmp[len] = (48 + (x % 10)) as u8;
        x /= 10;
        len += 1;
    }
    var j = len - 1;
    while j >= 0 {
        out.push(tmp[j]);
        j -= 1;
    }
    out.push(10);
    return 0;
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
