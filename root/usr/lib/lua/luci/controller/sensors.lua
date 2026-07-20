module("luci.controller.sensors", package.seeall)

function index()
    if not nixio.fs.access("/etc/fan_config") then
        return
    end

    local page = entry({"admin", "status", "sensors"}, template("sensors_monitor"), _("硬件监控"), 90)
    page.dependent = true
    page.acl_depends = { "luci-app-sensors" }

    entry({"admin", "status", "sensors", "data"}, call("action_data")).leaf = true
    entry({"admin", "status", "sensors", "setfan"}, call("action_setfan")).leaf = true
    entry({"admin", "status", "sensors", "settemp"}, call("action_settemp")).leaf = true
    entry({"admin", "status", "sensors", "setmode"}, call("action_setmode")).leaf = true
    entry({"admin", "status", "sensors", "setbackend"}, call("action_setbackend")).leaf = true
    entry({"admin", "status", "sensors", "setpid"}, call("action_setpid")).leaf = true
end

function action_data()
    luci.http.prepare_content("application/json")
    luci.http.write(luci.sys.exec("/usr/bin/sensors_monitor"))
end

local function get_backend()
    local backend = luci.sys.exec("grep '^control_backend=' /etc/fan_config 2>/dev/null | cut -d= -f2"):gsub("%s+", "")
    if backend ~= "raw" then
        backend = "dts"
    end
    return backend
end

local function write_json(status, body)
    if status and status ~= 200 then
        luci.http.status(status, body)
    end
    luci.http.prepare_content("application/json")
    luci.http.write(body)
end

local function require_raw_backend()
    if get_backend() ~= "raw" then
        write_json(409, '{"result": "error", "message": "当前是 DTS 内核控制模式，请先切换到脚本接管控制模式。"}')
        return false
    end
    return true
end

local function set_config(key, value)
    os.execute("grep -q '^" .. key .. "=' /etc/fan_config && sed -i 's/^" .. key .. "=.*/" .. key .. "=" .. value .. "/' /etc/fan_config || echo '" .. key .. "=" .. value .. "' >> /etc/fan_config")
end

function action_setbackend()
    local backend = luci.http.formvalue("backend")
    if backend == "dts" or backend == "raw" then
        set_config("control_backend", backend)
        if backend == "dts" then
            set_config("mode", "auto")
        end
        os.execute("/etc/init.d/fancontrol restart >/tmp/fancontrol-switch.log 2>&1 &")
        write_json(200, '{"result": "success", "message": "风扇控制方式已切换"}')
    else
        write_json(400, '{"result": "error", "message": "无效的风扇控制方式"}')
    end
end

function action_setfan()
    if not require_raw_backend() then return end
    local fan_percent = luci.http.formvalue("fan_percent")
    local n = tonumber(fan_percent)
    if n and n >= 0 and n <= 100 then
        os.execute("sed -i 's/^mode=.*/mode=manual/' /etc/fan_config")
        local result = luci.sys.exec("/usr/bin/set_fan_speed " .. tostring(math.floor(n)))
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "success", "message": "' .. result:gsub('"', '\\"'):gsub("\n", "") .. '"}')
    else
        luci.http.status(400, "Invalid parameter")
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "error", "message": "Invalid fan percentage"}')
    end
end

function action_settemp()
    if not require_raw_backend() then return end
    local target_temp = luci.http.formvalue("target_temp")
    local n = tonumber(target_temp)
    if n and n >= 40 and n <= 80 then
        os.execute("sed -i 's/^target_temp=.*/target_temp=" .. tostring(math.floor(n)) .. "/' /etc/fan_config")
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "success", "message": "Target temperature set to ' .. tostring(math.floor(n)) .. '"}')
    else
        luci.http.status(400, "Invalid parameter")
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "error", "message": "Invalid temperature value"}')
    end
end

function action_setmode()
    if not require_raw_backend() then return end
    local mode = luci.http.formvalue("mode")
    if mode == "auto" or mode == "manual" then
        os.execute("sed -i 's/^mode=.*/mode=" .. mode .. "/' /etc/fan_config")

        if mode == "manual" then
            local fan_percent = luci.http.formvalue("fan_percent")
            local n = tonumber(fan_percent)
            if n and n >= 0 and n <= 100 then
                os.execute("/usr/bin/set_fan_speed " .. tostring(math.floor(n)))
            end
        end

        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "success", "message": "Mode set to ' .. mode .. '"}')
    else
        luci.http.status(400, "Invalid parameter")
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "error", "message": "Invalid mode"}')
    end
end

function action_setpid()
    if not require_raw_backend() then return end
    local kp = luci.http.formvalue("kp")
    local ki = luci.http.formvalue("ki")
    local kd = luci.http.formvalue("kd")
    local cycle = luci.http.formvalue("cycle")

    local nkp = tonumber(kp)
    local nki = tonumber(ki)
    local nkd = tonumber(kd)
    local ncycle = tonumber(cycle)

    if nkp and nki and nkd and ncycle
       and nkp >= 0.1 and nkp <= 20
       and nki >= 0.01 and nki <= 5
       and nkd >= 0 and nkd <= 10
       and ncycle >= 1 and ncycle <= 10 then
        os.execute("sed -i 's/^kp=.*/kp=" .. tostring(nkp) .. "/' /etc/fan_config")
        os.execute("sed -i 's/^ki=.*/ki=" .. tostring(nki) .. "/' /etc/fan_config")
        os.execute("sed -i 's/^kd=.*/kd=" .. tostring(nkd) .. "/' /etc/fan_config")
        os.execute("sed -i 's/^cycle=.*/cycle=" .. tostring(math.floor(ncycle)) .. "/' /etc/fan_config")

        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "success", "message": "PID parameters updated"}')
    else
        luci.http.status(400, "Invalid parameter")
        luci.http.prepare_content("application/json")
        luci.http.write('{"result": "error", "message": "Invalid PID parameters"}')
    end
end
