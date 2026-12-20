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
}
