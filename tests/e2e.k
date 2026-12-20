import std;
import proc_pidfile from "..";

fn main() {
    var pf = proc_pidfile::PidFile { .. };
    // 01: claim by pid 100, reject live contention by 200
    assert(proc_pidfile::claim_pid(pf, 100) == 0 && pf.owner_pid == 100);
    let rc_busy = proc_pidfile::claim_pid(pf, 200);
    assert(rc_busy == 2 && pf.owner_pid == 100 && proc_pidfile::pidfile_diagnostic(rc_busy) == "pidfile held by live process");

    // 02: stale takeover after owner dies
    proc_pidfile::mark_owner_dead(pf);
    assert(proc_pidfile::claim_pid(pf, 200) == 0 && pf.owner_pid == 200 && pf.owner_alive);

    // 03: release by owner only
    assert(proc_pidfile::release_pid(pf, 100) == 3);
    assert(proc_pidfile::release_pid(pf, 200) == 0 && !pf.locked);

    // 04: invalid pid & not-owner diagnostics
    let rc_inv = proc_pidfile::claim_pid(pf, 0);
    assert(rc_inv == 1 && proc_pidfile::pidfile_diagnostic(rc_inv) == "invalid pid");
    assert(proc_pidfile::pidfile_diagnostic(3) == "not current pidfile owner");
    assert(proc_pidfile::pidfile_diagnostic(0) == "ok");
    print("E2E OK");
}
