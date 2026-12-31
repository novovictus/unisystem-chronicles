#!/usr/bin/env python3
"""Offline synthetic test of the actual Lua program and Python verification helpers.
No game data. Linux: liblua5.4 or liblua5.3 shared library required.
"""
import ctypes
import ctypes.util
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile
import run_vs_bank_test as runner

LUA = r'''
local function region(size)
    local r = {size=size, buf={}}
    function r:write_u8(i,b)
        assert(i>=0 and i<self.size)
        self.buf[i]=b
    end
    function r:read_u8(i)
        assert(i>=0 and i<self.size)
        return self.buf[i]
    end
    return r
end
local prg,chr=region(32768),region(16384)
local order={"6D","6C","6B","6A","8B","8A"}
local scr={}
local machine={memory={regions={[":prg"]=prg,[":gfx1"]=chr}},screens={test=scr},
               resets=0, exited=false}
local expected_seq={0,1,2,3,0}
local snapshots=0
local callback
function machine:soft_reset() self.resets=self.resets+1 end
function machine:exit() self.exited=true end
function scr:snapshot(path)
    snapshots=snapshots+1
    local bank=expected_seq[snapshots]
    assert(bank ~= nil)
    assert(machine.resets==snapshots)
    -- Check every byte independently of the bank switcher's algorithm.
    for i=1,6 do
        local target,off
        if i<=4 then target,off=prg,(i-1)*8192 else target,off=chr,(i-5)*8192 end
        for k=0,8191 do
            assert(target.buf[off+k]==((bank*61+i*23+k*7+math.floor(k/256))%256),
                   "wrong bank/socket/offset")
        end
    end
    local f=assert(io.open(path,"wb"))
    f:write("\137PNG\13\10\26\10" .. string.rep("x",40))
    f:close()
end
manager={machine=machine}
emu={add_machine_frame_notifier=function(f) callback=f; return {} end}
local origprint=print
local log=assert(io.open(os.getenv("VS_BANK_OUTPUT").."/mame.log","w"))
print=function(s) log:write(s.."\n"); log:flush(); origprint(s) end
dofile(assert(os.getenv("VS_BANK_SCRIPT")))
assert(callback, "notifier missing")
for i=1,300 do callback() end
assert(machine.exited and snapshots==5 and machine.resets==5,"cycle did not finish")
log:close()
'''


def execute_lua(script):
    name = ctypes.util.find_library("lua5.4") or ctypes.util.find_library("lua5.3")
    if not name:
        raise RuntimeError("Install Lua 5.4/5.3 shared library to run synthetic Lua test")
    lib = ctypes.CDLL(name)
    lib.luaL_newstate.restype = ctypes.c_void_p
    lib.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lib.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lib.luaL_loadstring.restype = ctypes.c_int
    lib.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int,
                               ctypes.c_longlong, ctypes.c_void_p]
    lib.lua_pcallk.restype = ctypes.c_int
    lib.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lib.lua_tolstring.restype = ctypes.c_char_p
    lib.lua_close.argtypes = [ctypes.c_void_p]
    state = lib.luaL_newstate()
    try:
        lib.luaL_openlibs(state)
        rc = lib.luaL_loadstring(state, script.encode())
        if rc == 0:
            rc = lib.lua_pcallk(state, 0, 0, 0, 0, None)
        if rc:
            raise RuntimeError(lib.lua_tolstring(state, -1, None).decode(errors="replace"))
    finally:
        lib.lua_close(state)


class Test(unittest.TestCase):
    def test_lua_cycle_and_marker_validation(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for i, socket in enumerate(("6D","6C","6B","6A","8B","8A"),1):
                data=bytes((bank*61+i*23+k*7+k//256)%256 for bank in range(4) for k in range(8192))
                (folder/f"{socket}_27C256.bin").write_bytes(data)
            env={"VS_BANK_IMAGES":tmp, "VS_BANK_OUTPUT":tmp, "VS_BANK_FRAMES":"60",
                 "VS_BANK_SEQUENCE":"0,1,2,3,0", "VS_BANK_SCRIPT":str(runner.HERE/"vs_bank_switch.lua")}
            with patch.dict(os.environ,env):
                execute_lua(LUA)
            log=folder/"mame.log"
            self.assertEqual(runner.verify_log(log,[0,1,2,3,0],folder),30)
            log.write_text(log.read_text().replace("VSBANK|READBACK_OK|2|6D|8192\n",""))
            with self.assertRaises(RuntimeError):
                runner.verify_log(log,[0,1,2,3,0],folder)

    def test_archive_lookup_by_hash(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp)/"synthetic.zip"
            data=b"this is synthetic input"
            with zipfile.ZipFile(p,"w") as z:
                z.writestr("renamed.dat",data)
                z.writestr("irrelevant.dat",b"xxxxx")
            key=(runner.digest(data,"sha1"),len(data))
            found=runner.collect_required([p],{key})
            self.assertEqual(found[key][0],data)
            self.assertEqual(found[key][1],"synthetic.zip:renamed.dat")

    def test_image_corruption_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder=Path(tmp)
            for socket in runner.SOCKETS:
                (folder/f"{socket}_27C256.bin").write_bytes(bytes(32768))
            with self.assertRaisesRegex(RuntimeError,"SHA-256 mismatch"):
                runner.verify_images(folder)


if __name__=="__main__":
    unittest.main(verbosity=2)
