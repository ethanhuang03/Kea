#!/usr/bin/env python3
"""Programs on your core (tb_core), on core + caches (tb_cpu), in parallel, each compared with Spike.
Normally started by make:   make progs BLOCK=core SUITE=user,bare      [PLUS="+stall=40"] [J=8]

  python3 scripts/progs.py core|cpu [-s suites] [-j 4] [--sim xrun] [-k part_of_a_name] [--plus "+..."]

Suites:
  user  rv64ui/um/ua without traps, with fast and with stalled memory        (Lab 3.7, 4.3)
  bare  sort, kernels, fencei; prints the IPC                                (Lab 3.7)
  rand  100 random programs; wide = random programs that fight for cache sets (Lab 3.7, 4.3)
  p     the tests in riscv-tests' own "p" environment: traps, CSRs, M/S/U    (Lab 5.1)
  irq   a program under random timer interrupts                              (Lab 5.1)
  v     user tests under demand-paged Sv39                                   (Lab 5.2)
  f     rv64uf/ud; fprand = random programs with F and D                     (Phase 6)
  perf  the counter test; wl = the workloads of Phase 7 with event totals    (Lab 7.1)
  c     rv64uc                                                               (Lab 7.5)
The instruction set follows CFG_FPU and CFG_RVC in common/rtl/ooo_pkg.sv. Programs, listings and Spike logs
are kept in build/sw, the trace of a failing run in build/<sim>/<block>/progs."""
import argparse, glob, hashlib, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

K = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RT = os.path.abspath(os.environ.get("RISCV_TESTS", K + "/../riscv-tests"))
SPIKE = os.environ.get("SPIKE", "spike")
C = K + "/build/sw"
GCC, OBJ, NM, DUMP = ("riscv64-unknown-elf-" + x for x in ("gcc", "objcopy", "nm", "objdump"))

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("block", choices=["core", "cpu"])
ap.add_argument("-s", default="user,bare"); ap.add_argument("-j", type=int, default=4)
ap.add_argument("--sim", default="xrun"); ap.add_argument("--plus", default="", help="extra plusargs for every run")
ap.add_argument("-k", default="", help="only programs whose name contains this")
A = ap.parse_args()
A.cpu = A.block == "cpu"
D = f"{K}/build/{A.sim}/{A.block}"
SIM = {"xrun": ["xrun", "-64bit", "-R", "-xmlibdirpath", D, "-l"], "vcs": [D + "/simv", "-l"], "verilator": [f"{D}/obj/Vtb_{A.block}"]}[A.sim]
PKG = open(K + "/common/rtl/ooo_pkg.sv").read()
on = lambda n: bool(re.search(rf"CFG_{n}\s*=\s*1", PKG))
FPU, RVC, PERF = on("FPU"), on("RVC"), on("PERF")
ISA = "rv64ima" + ("fd" if FPU else "") + ("c" if RVC else "") + "_zicsr_zifencei"
for t in (GCC, SPIKE):
    if not shutil.which(t): sys.exit(f"{t} not found: see scripts/check_tools.sh")
if not os.path.isdir(RT + "/isa"): sys.exit(f"riscv-tests not found in {RT}: bash scripts/get_sources.sh, or set RISCV_TESTS")

def sh(cmd, **kw):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, **kw)

STALL = "+axi_stall=40 +axi_lat=6 +seed=3" if A.cpu else "+stall=40 +dlat=5 +ilat=3 +seed=5"
VSTALL = "+axi_stall=30 +axi_lat=9 +seed=7" if A.cpu else "+stall=30 +ilat=3 +dlat=4 +seed=7"
# need PMP, triggers, the time CSR, ITLB aliasing or a handler for misaligned accesses; lrsc and mcsr differ in Spike
SKIP_P = {"rv64si/icache-alias", "rv64ui/ma_data", "rv64ua/lrsc", "rv64mi/mcsr", "rv64mi/breakpoint",
          "rv64mi/pmpaddr", "rv64mi/zicntr", "rv64mi/instret_overflow"} | ({"rv64mi/ma_fetch"} if RVC else set())

def tests(dirs, skip=()):
    out = []
    for d in dirs:
        for f in sorted(glob.glob(f"{RT}/isa/{d}/*.S")):
            t = f"{d}/{os.path.basename(f)[:-2]}"
            if t not in skip and not (t.endswith("/fence_i") and not RVC): out.append(t)
    return out

def jobs():
    j, s = [], A.s.split(",")
    mabi = ["-mabi=lp64", "-static", "-nostdlib", "-nostartfiles"]
    def user(t, plus):
        j.append((t, [f"-march={ISA}", *mabi, f"-I{K}/sw/env/kea", f"-I{RT}/isa/macros/scalar",
                      f"-T{K}/sw/env/kea/link.ld", f"{RT}/isa/{t}.S"], plus, False))
    def env(t, e, plus):
        x = [f"{RT}/env/v/entry.S", f"{RT}/env/v/vm.c", f"{RT}/env/v/string.c"] if e == "v" else []
        ent = hashlib.md5(t.split("/")[1].encode()).hexdigest()[:6]
        march = ISA if FPU else ("rv64imaf" + ("c" if RVC else "") + "_zicsr_zifencei" if e == "v" else ISA)
        j.append((f"{t}-{e}", [f"-march={march}", *mabi, "-mcmodel=medany", "-fvisibility=hidden",
                  f"-I{K}/sw/include", f"-I{RT}/env/{e}", f"-I{RT}/isa/macros/scalar", f"-T{RT}/env/{e}/link.ld",
                  f"{RT}/isa/{t}.S", *x, f"-DENTROPY=0x{ent}", "-std=gnu99", "-O2"], plus + " +traps_ok", False))
    if "user" in s:
        for p in ("", STALL):
            for t in tests(["rv64ui", "rv64um", "rv64ua"], {"rv64ui/ma_data", "rv64ui/fence_i"}): user(t, p)
    if "p" in s:
        for t in tests(["rv64ui", "rv64um", "rv64ua", "rv64mi", "rv64si"], SKIP_P): env(t, "p", "")
    if "v" in s:
        for p in ("", VSTALL):
            for t in tests(["rv64ui", "rv64um", "rv64ua"], {"rv64ui/ma_data", "rv64ua/lrsc"}): env(t, "v", p)
    if "f" in s:
        for t in tests(["rv64uf", "rv64ud"]):
            env(t, "p", ""); env(t, "v", ""); env(t, "p", STALL)
    if "c" in s:
        for t in tests(["rv64uc"]): env(t, "p", ""); env(t, "v", ""); env(t, "p", STALL)
    if "bare" in s:
        for p in ("", STALL):
            for b in ("sort", "kernels", "fencei"):
                src = [f"{K}/sw/bare/{b}.S"] if os.path.exists(f"{K}/sw/bare/{b}.S") else [f"{K}/sw/bare/crt0.S", f"{K}/sw/bare/{b}.c"]
                ld = f"{K}/sw/env/kea/link.ld" if b == "fencei" else f"{K}/sw/bare/link.ld"
                # fencei patches a 4-byte instruction in place, so it is built without C
                j.append((f"bare/{b}", ["-O2", f"-march={'rv64ima_zicsr_zifencei' if b == 'fencei' else ISA}", *mabi, "-mcmodel=medany", "-T", ld, *src], p, False))
    if "perf" in s and PERF:
        j.append(("bare/perf", [f"-march={ISA}", *mabi, f"-T{K}/sw/env/kea/link.ld", f"{K}/sw/bare/perf.S"], "+traps_ok", True))
    if "wl" in s:
        CM = os.environ.get("COREMARK", K + "/../coremark")
        cm = [f"{K}/sw/coremark/port.c"] + [f"{CM}/core_{x}.c" for x in ("list_join", "main", "matrix", "state", "util")]
        w = {"sort": ["sort.c"], "kernels": ["kernels.c"], "stream": ["stream.c"], "chase": ["chase.c"]}
        for b, src in w.items():
            j.append((f"wl/{b}", ["-O2", f"-march={ISA}", *mabi, "-mcmodel=medany", "-T", f"{K}/sw/bare/link.ld", f"{K}/sw/bare/crt0.S",
                      f"{K}/sw/bare/{src[0]}"], "+perf " + A.plus, True))
        if os.path.isdir(CM): j.append(("wl/coremark", ["-O2", f"-march={ISA}", *mabi, "-mcmodel=medany", "-T", f"{K}/sw/bare/link.ld", "-DITERATIONS=3",
                  "-DPERFORMANCE_RUN=1", f"-I{K}/sw/coremark", f"-I{CM}", f"{K}/sw/bare/crt0.S", *cm], "+perf " + A.plus, True))
    if "irq" in s and not A.cpu:
        for p in ("+irq_gap=80", "+irq_gap=400", "+irq_gap=3000", "+irq_gap=200 +stall=30 +dlat=4 +ilat=3"):
            j.append(("bare/irq", [f"-march={ISA}", *mabi, f"-T{K}/sw/env/kea/link.ld", f"{K}/sw/bare/irq.S"], p + " +traps_ok", True))
    if "wide" in s:
        for lo, p in ((1, ""), (200, "+axi_stall=40 +axi_lat=5 +seed=4")):
            for i in range(lo, lo + 40):
                j.append((f"wide/r{i}", ["RAND", str(i), "600", "wide"], p, False))
    if "fprand" in s:
        for lo, n, p in ((1, 500, ""), (1000, 800, "+axi_stall=40 +axi_lat=5 +seed=4" if A.cpu else "+stall=40 +dlat=6 +ilat=2 +seed=11")):
            for i in range(lo, lo + 60):
                j.append((f"fprand/{'w' if A.cpu else 'r'}{i}", ["RAND", str(i), str(n), "fp"] + (["wide"] if A.cpu else []), p, False))
    if "rand" in s:
        for lo, n, p in ((1, 400, ""), (1000, 800, "+stall=40 +dlat=6 +ilat=2 +seed=11")):
            for i in range(lo, lo + 50):
                j.append((f"rand/r{i}", ["RAND", str(i), str(n)], p, False))
    return [x for x in j if A.k in x[0]]

def prepare(name, cc):
    """Compile, unless this very command and these sources were compiled before (the key is kept in <name>.key)."""
    key = hashlib.md5((" ".join(cc) + ISA + "".join(open(f).read() for f in cc if f.startswith(K) and os.path.isfile(f))).encode()).hexdigest()
    b = f"{C}/{name.replace('/', '-')}"
    if os.path.exists(b + ".key") and open(b + ".key").read() == key: return b, None
    if cc[0] == "RAND":
        open(b + ".S", "w").write(sh([sys.executable, K + "/verif/cosim/rand_prog.py", *cc[1:]]).stdout)
        cc = [f"-march={ISA}", "-mabi=lp64", "-static", "-nostdlib", "-nostartfiles", f"-T{K}/sw/env/kea/link.ld", b + ".S"]
    r = sh([GCC, *cc, "-o", b + ".elf"])
    if r.returncode: return b, "compile: " + r.stdout[:300]
    sh([OBJ, "-O", "verilog", "--change-addresses", "-0x80000000", b + ".elf", b + ".hex"])
    open(b + ".dis", "w").write(sh([DUMP, "-d", "-M", "no-aliases", b + ".elf"]).stdout)
    sy = dict((l.split()[2], l.split()[0]) for l in sh([NM, b + ".elf"]).stdout.splitlines() if len(l.split()) == 3)
    args = f"+hex={os.path.relpath(b, K)}.hex +tohost={sy['tohost']}" + (f" +irq_ack={sy['irq_ack']}" if "irq_ack" in sy else "")
    if name not in ("bare/irq", "bare/perf") and not name.startswith("wl"):
        subprocess.run(f"timeout 60 {SPIKE} --isa={ISA} --pmpregions=0 -l --log-commits {b}.elf 2>&1 >/dev/null | head -n 400000 > {b}.spike", shell=True)
        args += f" +spike={os.path.relpath(b, K)}.spike"
    open(b + ".args", "w").write(args + "\n")           # for make sim ... PROG=<name>
    open(b + ".key", "w").write(key)
    return b, None

def run(job):
    i, (name, cc, plus, nospike) = job
    b, err = prepare(name, cc)
    if err: return name, plus, False, err, ""
    tr, lg = f"{D}/progs/{i}.trace", f"{D}/progs/{i}.log"
    cmd = [*SIM, *([lg] if A.sim != "verilator" else []), *open(b + ".args").read().split(), f"+trace={tr}", *plus.split(), *A.plus.split()]
    try: o = sh(cmd, timeout=600, cwd=K).stdout
    except subprocess.TimeoutExpired: return name, plus, False, "simulator timeout", ""
    ok = "TEST PASSED" in o and "ERROR" not in o
    msg = "" if ok else " ".join(l for l in o.splitlines() if "ERROR" in l or "TEST" in l or "Assert" in l)[:300]
    if not nospike:
        c = sh(["python3", K + "/verif/cosim/trace_compare.py", tr, b + ".spike", "16"])
        if c.returncode: ok = False; msg += " | " + " / ".join(c.stdout.splitlines()[:8])
    if ok and os.path.exists(tr): os.remove(tr)
    elif not ok: msg += f"\n     trace {os.path.relpath(tr, K)}, listing and Spike log {os.path.relpath(b, K)}.dis .spike"
    m = re.search(r"cycles \d+ commits \d+ IPC [\d.]+", o)
    st = m.group(0) if m else ""
    if "+perf" in plus: st += " | " + " ".join(x[3:] for x in o.split() if re.match(r"EV_\w+=[1-9]", x))
    return name, plus, ok, msg, st

os.makedirs(C, exist_ok=True); os.makedirs(D + "/progs", exist_ok=True)
J = jobs(); bad = 0; cnt = {}
if not J: sys.exit(f"nothing to run in suite {A.s}")
# compile the distinct programs first, so two jobs never build the same one at once
with ThreadPoolExecutor(A.j) as ex:
    uniq = {(n, tuple(c)): c for n, c, _, _ in J}
    list(ex.map(lambda x: prepare(x[0][0], list(x[1])), uniq.items()))
    for name, plus, ok, msg, stat in ex.map(run, enumerate(J)):
        s = name.split("/")[0] + ("-" + name.rsplit("-", 1)[1] if name.endswith(("-p", "-v")) else "") + (" stalled" if "stall" in plus else "")
        cnt.setdefault(s, [0, 0])[0 if ok else 1] += 1
        if name.startswith(("bare", "wl")) and "irq" not in name and ok: print(f"  {name} [{plus}] {stat}")
        if not ok: bad += 1; print(f"FAIL {name} [{plus}] {msg}")
print(f"{A.block} {ISA}: " + ", ".join(f"{k} {v[0]}/{sum(v)}" for k, v in cnt.items()))
print("ALL PASSED" if not bad else f"{bad} FAILED"); sys.exit(bool(bad))
