-- UniSystem Chronicles P0: model the common external A14/A13 selector.
-- The six 32KiB images remain intact on disk. Only emulated ROM regions change.
if _G.vsbank and _G.vsbank.initialized then
    print("VSBANK|REENTRY_IGNORED")
    return
end

local m = manager.machine
local function fail(message)
    print("VSBANK|FAIL|" .. tostring(message))
    m:exit()
end

local function main()
    local dir = assert(os.getenv("VS_BANK_IMAGES"), "VS_BANK_IMAGES not set")
    local out = assert(os.getenv("VS_BANK_OUTPUT"), "VS_BANK_OUTPUT not set")
    local frame_target = tonumber(os.getenv("VS_BANK_FRAMES") or "600")
    assert(frame_target and frame_target >= 60 and frame_target % 1 == 0, "invalid frame count")
    local games = {[0]="suprmrio", "iceclimba", "excitebkj", "cluclu"}
    local sockets = {"6D","6C","6B","6A","8B","8A"}
    local regions = m.memory.regions
    local prg = assert(regions[":prg"], "missing :prg region")
    local chr = assert(regions[":gfx1"], "missing :gfx1 region")
    assert(prg.size == 32768 and chr.size == 16384, "unexpected ROM region sizes")
    local images = {}
    for _, socket in ipairs(sockets) do
        local f = assert(io.open(dir .. "/" .. socket .. "_27C256.bin", "rb"))
        local data = f:read("*a")
        f:close()
        assert(#data == 32768, "wrong image length: " .. socket)
        images[socket] = data
    end
    local screen
    for _, s in pairs(m.screens) do
        assert(not screen, "expected one screen")
        screen = s
    end
    assert(screen, "no emulated screen")
    local vs = {initialized=true, current=nil, frames=0, failed=false}
    _G.vsbank = vs
    local mapping = {{prg,0},{prg,8192},{prg,16384},{prg,24576},{chr,0},{chr,8192}}

    function vs.select(bank)
        assert(type(bank)=="number" and bank%1==0 and bank>=0 and bank<=3, "bank must be 0..3")
        local a14, a13 = math.floor(bank/2), bank%2
        local offset = a14*16384 + a13*8192
        print(string.format("VSBANK|SELECT|%d|%d%d|0x%04X|%s",bank,a14,a13,offset,games[bank]))
        for i, socket in ipairs(sockets) do
            local region, base = mapping[i][1], mapping[i][2]
            local bytes = images[socket]:sub(offset+1,offset+8192)
            for j=1,8192 do region:write_u8(base+j-1,bytes:byte(j)) end
        end
        -- Read every emulated byte back from both mapped regions.
        for i, socket in ipairs(sockets) do
            local region, base = mapping[i][1], mapping[i][2]
            local bytes = images[socket]:sub(offset+1,offset+8192)
            for j=1,8192 do
                assert(region:read_u8(base+j-1)==bytes:byte(j),
                    string.format("bank %d socket %s byte %d mismatch",bank,socket,j-1))
            end
            print(string.format("VSBANK|READBACK_OK|%d|%s|8192",bank,socket))
        end
        vs.current, vs.frames = bank, 0
        m:soft_reset()
    end

    function vs.select_bits(a14,a13)
        assert((a14==0 or a14==1) and (a13==0 or a13==1), "bits must be zero or one")
        vs.select(a14*2+a13)
    end

    local seq = {}
    local raw = os.getenv("VS_BANK_SEQUENCE") or "0,1,2,3,0"
    local manual = raw == "manual"
    if not manual then
        assert(raw:match("^[0-3][,0-3]*$") and not raw:find(",,") and raw:sub(-1)~=",", "bad sequence")
        for v in raw:gmatch("[^,]+") do
            assert(v:match("^[0-3]$"),"bad sequence element")
            seq[#seq+1]=tonumber(v)
        end
    else seq={0} end
    local step=1
    local driver=os.getenv("VS_GAMEPLAY_DRIVER")
    local ports=m.ioport.ports
    local pressed={}
    local function change(port,mask,value)
        assert(mask~=8,"unused bit must never be driven")
        local field
        for _,f in pairs(assert(ports[port]).fields) do if f.mask==mask then field=f;break end end
        assert(field,string.format("missing field %s %02X",port,mask))
        field:set_value(value)
        print(string.format("INPUT|%s|%d|%d|%d|%s|0x%02X|%s|%d|read=0x%02X",driver,step,vs.current,vs.frames,port,mask,field.name,value,ports[port]:read()))
        if value==1 then pressed[port..":"..mask]={port,mask} else pressed[port..":"..mask]=nil end
    end
    local function release()
        local list={}
        for _,v in pairs(pressed) do list[#list+1]=v end
        for _,v in ipairs(list) do change(v[1],v[2],0) end
    end
    local function snap(label)
        local name=string.format("%02d_bank%d_%04d_%s.png",step,vs.current,vs.frames,label)
        assert(not screen:snapshot(out.."/"..name))
        print(string.format("SHOT|%s|%d|%d|%d|%s",driver,step,vs.current,vs.frames,name))
    end
    -- Identical physical port schedule across every bank: right IN0 and left IN1.
    -- One coin then blue select. Each normal action is tested independently.
    local events={
      [300]={"snap","boot"},[310]={"on",":COINS1",32},[316]={"off",":COINS1",32},
      [345]={"snap","credit"},[350]={"on",":IN0",4},[365]={"off",":IN0",4},
      [450]={"on",":IN0",1},[456]={"off",":IN0",1},[470]={"on",":IN1",1},[476]={"off",":IN1",1},
      [900]={"snap","baseline"},[910]={"on",":IN1",128},[940]={"snap","left_right_30"},[950]={"release"},
      [970]={"snap","before_left_A"},[980]={"on",":IN1",1},[1010]={"snap","left_A_30"},[1040]={"snap","left_A_60"},[1050]={"release"},
      [1070]={"snap","before_left_B"},[1080]={"on",":IN1",2},[1110]={"snap","left_B_30"},[1140]={"snap","left_B_60"},[1150]={"release"},
      [1170]={"snap","before_right_walk"},[1180]={"on",":IN0",128},[1210]={"snap","right_walk_30"},[1220]={"release"},
      [1240]={"snap","before_right_run"},[1250]={"on",":IN0",128},[1251]={"on",":IN0",2},[1280]={"snap","right_run_30"},[1290]={"release"},
      [1310]={"snap","before_left_run"},[1320]={"on",":IN1",128},[1321]={"on",":IN1",2},[1350]={"snap","left_run_30"},[1360]={"release"},
      [1380]={"snap","final"}
    }
    local function on_frame()
        if vs.failed or manual or vs.current==nil then return end
        vs.frames=vs.frames+1
        local ok,err=pcall(function()
            local event=events[vs.frames]
            if event then
                if event[1]=="snap" then snap(event[2])
                elseif event[1]=="release" then release()
                else change(event[2],event[3],event[1]=="on" and 1 or 0) end
            end
            if vs.frames>=1400 then
                release()
                step=step+1
                if step>#seq then vs.current=nil; print("VSBANK|DONE"); m:exit()
                else vs.select(seq[step]) end
            end
        end)
        if not ok then vs.failed=true;fail(err) end
    end
    if not manual then
        if emu.add_machine_frame_notifier then
            vs.subscription=emu.add_machine_frame_notifier(on_frame)
        elseif emu.register_frame then
            emu.register_frame(on_frame)
        else error("no supported frame notifier in this MAME build") end
    end
    vs.select(seq[1])
    if manual then print("VSBANK|MANUAL|vsbank.select_bits(A14,A13)") end
end

local ok, err = pcall(main)
if not ok then fail(err) end
