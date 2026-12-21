import std;
import proc_pidfile from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    // state 0=unlocked, 1=locked_alive(pid=1), 2=locked_stale(pid=1)
    for st in 0..3 {
        for pid in -1..4 {
            var pf = proc_pidfile::PidFile {
                locked:      st != 0,
                owner_pid:   if st == 0 { 0 } else { 1 },
                owner_alive: st == 1,
                claims:      0,
            };
            let valid = pid > 0;
            let conflict = st == 1 && pid != 1;
            let want = valid && !conflict;
            let rc = proc_pidfile::claim_pid(pf, pid);
            var ok = true;
            if want {
                if rc != 0 || !pf.locked || pf.owner_pid != pid || !pf.owner_alive { ok = false; }
            } else {
                if rc == 0 || pf.owner_pid != (if st == 0 { 0 } else { 1 }) { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var pf = proc_pidfile::PidFile { .. };
    let rc1 = proc_pidfile::claim_pid(pf, 4242);
    law(k, true, rc1 == 0 && proc_pidfile::is_locked(pf) && proc_pidfile::is_owner(pf, 4242), !proc_pidfile::is_stale(pf)); k += 1;
    proc_pidfile::mark_owner_dead(pf);
    law(k, true, proc_pidfile::is_stale(pf), proc_pidfile::is_owner(pf, 4242)); k += 1;
    var buf: u8[>..] = [];
    let rf = proc_pidfile::format_pid(4242, buf);
    let parsed = proc_pidfile::parse_pid(buf[..]);
    law(k, true, rf == 0 && parsed == 4242, proc_pidfile::parse_pid("0\n") == -1); k += 1;
}
