#!/usr/bin/env python3
"""UniSystem P0 MAME bank-selection experiment. Python 3.9+, stdlib only."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile

HERE = Path(__file__).resolve().parent
PLAN = json.loads((HERE / "p0_plan.json").read_text(encoding="utf-8"))
GAMES = PLAN["banks"]
SOCKETS = list(PLAN["images"])
LAYOUT = {(region, index * PLAN["bank_size"]): socket
          for region, sockets in PLAN["regions"].items()
          for index, socket in enumerate(sockets)}


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def digest(data, algorithm="sha256"):
    return hashlib.new(algorithm, data).hexdigest()


def verify_images(folder):
    result = {}
    for socket, expected in PLAN["images"].items():
        p = folder / f"{socket}_27C256.bin"
        data = p.read_bytes()
        require(len(data) == PLAN["image_size"], f"Bad size: {p}")
        require(digest(data) == expected, f"SHA-256 mismatch: {p}")
        result[socket] = data
        print(f"IMAGE OK {socket}: {expected}", flush=True)
    for game in GAMES:
        start = game["bank"] * PLAN["bank_size"]
        for socket, expected in game["parts"].items():
            data = result[socket][start:start + PLAN["bank_size"]]
            require(digest(data, "sha1") == expected,
                    f"Bank {game['bank']} {socket}: slice SHA-1 mismatch")
        print(f"BANK {game['bank']} {game['set']}: 6/6 SHA-1 OK", flush=True)
    return result


def run_command(args, logfile, timeout, env=None):
    print("RUN", subprocess.list2cmdline([str(x) for x in args]), flush=True)
    with logfile.open("w", encoding="utf-8") as f:
        f.write("COMMAND: " + subprocess.list2cmdline([str(x) for x in args]) + "\n")
        f.flush()
        try:
            return subprocess.run([str(x) for x in args], stdout=f,
                                  stderr=subprocess.STDOUT, env=env,
                                  timeout=timeout, check=False).returncode
        except subprocess.TimeoutExpired:
            f.write("\nLAUNCHER TIMEOUT\n")
            return -1


def list_game(mame, game, output):
    setname = game["set"]
    p = subprocess.run([mame, "-listxml", setname], capture_output=True, timeout=90)
    (output / (setname + ".xml")).write_bytes(p.stdout)
    (output / (setname + "_listxml.stderr.txt")).write_bytes(p.stderr)
    require(p.returncode == 0, f"MAME -listxml failed for {setname}")
    machine = ET.fromstring(p.stdout).find(f"./machine[@name='{setname}']")
    require(machine is not None, f"MAME lacks set {setname}")
    roms = []
    seen = set()
    for r in machine.findall("rom"):
        if r.get("status") == "nodump" or r.get("optional") == "yes":
            continue
        name, sha1 = r.get("name"), r.get("sha1")
        require(name and sha1 and r.get("size"), f"Missing ROM identity: {setname} {r.attrib}")
        require(Path(name).name == name and "/" not in name and "\\" not in name,
                f"Unexpected ROM filename: {name}")
        region = r.get("region", "").lstrip(":")
        size = int(r.get("size"))
        offset = int(r.get("offset", "0"), 16)
        roms.append((name, sha1.lower(), size))
        if (region, offset) in LAYOUT:
            socket = LAYOUT[(region, offset)]
            require(size == PLAN["bank_size"] and sha1.lower() == game["parts"][socket],
                    f"MAME reference differs: {setname} {region}:{offset:X} {socket}")
            seen.add(socket)
    require(seen == set(SOCKETS), f"{setname}: MAME does not expose expected 6-ROM layout, got {seen}")
    return roms


def source_archives(root):
    # Restrict to the supplied collection, not logs, generated results or external downloads.
    archives = sorted(root.glob("*/*/*.zip"))
    archives += sorted(root.glob("*.zip"))
    require(archives, f"No source ZIPs found under {root}; expected PPU/Category/*.zip")
    return archives


def collect_required(archives, required):
    found = {}
    sizes = {size for _, size in required}
    for archive in archives:
        try:
            with zipfile.ZipFile(archive) as z:
                for info in z.infolist():
                    if info.is_dir() or info.file_size not in sizes:
                        continue
                    with z.open(info) as f:
                        data = f.read(info.file_size + 1)
                    if len(data) != info.file_size:
                        continue
                    key = (digest(data, "sha1"), len(data))
                    if key in required and key not in found:
                        found[key] = (data, f"{archive.name}:{info.filename}")
        except (zipfile.BadZipFile, OSError, RuntimeError) as exc:
            print(f"WARNING skipped archive {archive}: {exc}", flush=True)
        if required <= set(found):
            break
    return found


def stage_roms(mame, root, temp, output):
    # Native boot ZIPs are staged temporarily from the user's own files only.
    # SHA-1 lookup resolves renamed/merged members and shared palette files.
    specs = {g["set"]: list_game(mame, g, output) for g in GAMES}
    required = {(sha1, size) for spec in specs.values() for _, sha1, size in spec}
    found = collect_required(source_archives(root), required)
    missing = [(name, sha1, size, setname) for setname, spec in specs.items()
               for name, sha1, size in spec if (sha1, size) not in found]
    (output / "source_inventory.json").write_text(json.dumps({
        "found": [{"sha1": k[0], "size": k[1], "source": v[1]} for k,v in found.items()],
        "missing": missing}, indent=2) + "\n", encoding="utf-8")
    require(not missing, f"Missing local MAME members: {missing}. Do not obtain ROMs externally.")
    roms = temp / "roms"
    roms.mkdir()
    for setname, spec in specs.items():
        with zipfile.ZipFile(roms / (setname + ".zip"), "w", zipfile.ZIP_DEFLATED) as z:
            for name, sha1, size in spec:
                z.writestr(name, found[(sha1, size)][0])
        rc = run_command([mame, "-verifyroms", setname, "-rompath", roms, "-noreadconfig"],
                         output / (setname + "_verifyroms.txt"), 90)
        require(rc == 0, f"Native MAME ROM audit failed: {setname}")
    return roms


def verify_log(logfile, sequence, output):
    log = logfile.read_text(encoding="utf-8", errors="replace")
    markers = [line.strip() for line in log.splitlines() if line.startswith("VSBANK|")]
    require(not any(x.startswith("VSBANK|FAIL|") for x in markers), "Lua reported FAIL")
    expected = []
    for step, bank in enumerate(sequence, 1):
        setname = GAMES[bank]["set"]
        expected.append(f"VSBANK|SELECT|{bank}|{bank:02b}|0x{bank*8192:04X}|{setname}")
        for socket in ("6D","6C","6B","6A","8B","8A"):
            expected.append(f"VSBANK|READBACK_OK|{bank}|{socket}|8192")
        name = f"{step:02d}_bank{bank}_{setname}.png"
        expected.append(f"VSBANK|SNAPSHOT|{step}|{bank}|{name}")
        p = output / name
        require(p.is_file() and p.stat().st_size > 24, f"Missing/empty screenshot: {name}")
        with p.open("rb") as f:
            require(f.read(8) == b"\x89PNG\r\n\x1a\n", f"Not a PNG: {name}")
    expected.append("VSBANK|DONE")
    actual = [line for line in markers if line != "VSBANK|REENTRY_IGNORED"]
    require(actual == expected, f"Unexpected/missing Lua markers; inspect {logfile}")
    return len(sequence) * 6


def run_case(mame, roms, images, temp, output, driver, sequence, args):
    output.mkdir()
    work = temp / output.name
    work.mkdir()
    for sub in ("cfg","nvram","state","snap","ini","diff"):
        (work / sub).mkdir()
    env = dict(os.environ, VS_BANK_IMAGES=str(images), VS_BANK_OUTPUT=str(output),
               VS_BANK_SEQUENCE=",".join(map(str, sequence)), VS_BANK_FRAMES=str(args.frames))
    command = [mame, driver, "-rompath", roms, "-autoboot_script", HERE / "vs_bank_switch.lua",
               "-autoboot_delay", "0", "-skip_gameinfo", "-noreadconfig", "-nothrottle",
               "-sound", "none", "-frameskip", "0", "-noautosave"]
    for option, sub in (("cfg_directory","cfg"), ("nvram_directory","nvram"),
                        ("state_directory","state"), ("snapshot_directory","snap"),
                        ("inipath","ini"), ("diff_directory","diff")):
        command += ["-" + option, work / sub]
    if args.headless:
        command += ["-video", "none"]
    if args.mame_arg:
        command.extend(args.mame_arg)
    logfile = output / "mame.log"
    rc = run_command(command, logfile, args.timeout, env)
    require(rc == 0, f"MAME exit code {rc}; inspect {logfile}")
    checks = verify_log(logfile, sequence, output)
    print(f"CASE PASS (byte readback and PNG capture): {output.name} {checks} slices", flush=True)
    return {"name":output.name,"driver":driver,"sequence":sequence,"readback_checks":checks,
            "status":"PASS_AUTOMATED","visual_boot":"PENDING_MANUAL_REVIEW"}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mame", default="mame", help="MAME executable")
    parser.add_argument("--test-root", type=Path, required=True, help="Synced Backup/Test")
    parser.add_argument("--images", type=Path, required=True, help="Prior smoke-test folder containing six .bin files")
    parser.add_argument("--output", type=Path, required=True, help="New nonexisting output directory")
    parser.add_argument("--mode", choices=("both","matched","cycle"), default="both")
    parser.add_argument("--frames", type=int, default=600)
    parser.add_argument("--timeout", type=int, default=300, help="Wall-clock seconds per MAME case")
    parser.add_argument("--headless", action="store_true", help="Use -video none; try Xvfb/window if capture fails")
    parser.add_argument("--mame-arg", action="append", help="Extra MAME arguments, e.g. --mame-arg=-window")
    args = parser.parse_args()
    require(60 <= args.frames <= 36000 and args.timeout > 0, "Invalid frames/timeout")
    root, images, output = (p.expanduser().resolve() for p in (args.test_root,args.images,args.output))
    require(root.is_dir() and images.is_dir(), "Test root or image directory not found")
    mame = shutil.which(args.mame)
    require(mame is not None, f"MAME executable not found: {args.mame}")
    output.mkdir(parents=True, exist_ok=False)
    summary = {"status":"FAIL","cases":[],"notes":"Automated checks do not establish gameplay or electrical compatibility."}
    try:
        require(run_command([mame,"-help"],output/"mame_version.txt",30)==0,"MAME version check failed")
        verify_images(images)
        summary["image_checks"] = "6 SHA-256 and 24 SHA-1 passed"
        with tempfile.TemporaryDirectory(prefix="unisystem_mame_") as tmp:
            temp = Path(tmp)
            roms = stage_roms(mame,root,temp,output)
            summary["native_audits"] = "4/4 passed"
            cases = []
            if args.mode in ("both","matched"):
                cases += [(f"matched_bank{g['bank']}_{g['set']}",g["set"],[g["bank"]]) for g in GAMES]
            if args.mode in ("both","cycle"):
                cases += [("cycle_suprmrio","suprmrio",[0,1,2,3,0])]
                cases += [("reverse_suprmrio","suprmrio",[0,3,2,1,0])]
            for name,driver,sequence in cases:
                try:
                    summary["cases"].append(run_case(mame,roms,images,temp,output/name,driver,sequence,args))
                except Exception as exc:
                    summary["cases"].append({"name":name,"status":"FAIL","error":str(exc)})
                    print(f"CASE FAIL {name}: {exc}",file=sys.stderr,flush=True)
            require(all(c["status"]=="PASS_AUTOMATED" for c in summary["cases"]), "One or more cases failed")
        summary["status"]="PASS_AUTOMATED_VISUAL_REVIEW_PENDING"
        return 0
    except Exception as exc:
        summary["error"] = str(exc)
        print(f"FAIL: {exc}", file=sys.stderr,flush=True)
        return 1
    finally:
        (output/"summary.json").write_text(json.dumps(summary,indent=2)+"\n",encoding="utf-8")
        print(f"Result: {summary['status']}; see {output/'summary.json'}",flush=True)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:
        print(f"FAIL: {exc}",file=sys.stderr)
        sys.exit(1)
