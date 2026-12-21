import std;
import proc_pidfile from "..";

fn main() {
    var pf = proc_pidfile::PidFile { .. };
    assert(!proc_pidfile::is_locked(pf) && !proc_pidfile::is_stale(pf));
    // 01: claim by pid 100, reject live contention by 200
    assert(proc_pidfile::claim_pid(pf, 100) == 0 && pf.owner_pid == 100);
    assert(proc_pidfile::is_locked(pf) && proc_pidfile::is_owner(pf, 100) && !proc_pidfile::is_owner(pf, 200));
    let rc_busy = proc_pidfile::claim_pid(pf, 200);
    assert(rc_busy == 2 && pf.owner_pid == 100 && proc_pidfile::pidfile_diagnostic(rc_busy) == "pidfile held by live process");

    // 02: stale takeover after owner dies
    proc_pidfile::mark_owner_dead(pf);
    assert(proc_pidfile::is_stale(pf));
    assert(proc_pidfile::claim_pid(pf, 200) == 0 && pf.owner_pid == 200 && pf.owner_alive && !proc_pidfile::is_stale(pf));

    // 03: release by owner only
    assert(proc_pidfile::release_pid(pf, 100) == 3);
    assert(proc_pidfile::release_pid(pf, 200) == 0 && !pf.locked);

    // 04: parse_pid & format_pid
    var buf: u8[>..] = [];
    assert(proc_pidfile::format_pid(12345, buf) == 0 && buf[..] == "12345\n");
    assert(proc_pidfile::parse_pid(buf[..]) == 12345);
    assert(proc_pidfile::parse_pid("  42\r\n") == 42);
    assert(proc_pidfile::parse_pid("0\n") == -1 && proc_pidfile::parse_pid("abc") == -1);
    assert(proc_pidfile::format_pid(0, buf) == 1);

    // 05: invalid pid & not-owner diagnostics
    let rc_inv = proc_pidfile::claim_pid(pf, 0);
    assert(rc_inv == 1 && proc_pidfile::pidfile_diagnostic(rc_inv) == "invalid pid");
    assert(proc_pidfile::pidfile_diagnostic(3) == "not current pidfile owner");
    assert(proc_pidfile::pidfile_diagnostic(0) == "ok");
    print("E2E OK");
}
