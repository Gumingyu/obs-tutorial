-- OBS 停止录制后：打开剪映，并在文件夹里选中刚录好的视频
obs = obslua

local jianying = ""
local is_windows = package.config:sub(1, 1) == "\\"

function script_description()
    return "停止录制后自动打开剪映，并定位刚录好的视频。录像路径和剪映路径建议使用纯英文。"
end

function script_properties()
    local props = obs.obs_properties_create()
    obs.obs_properties_add_path(props, "jianying", "剪映程序或快捷方式（Mac 可留空）",
        obs.OBS_PATH_FILE, "*.*", nil)
    return props
end

function script_update(settings)
    jianying = obs.obs_data_get_string(settings, "jianying")
end

local function open_after_record(event)
    if event ~= obs.OBS_FRONTEND_EVENT_RECORDING_STOPPED then return end
    local file = obs.obs_frontend_get_last_recording()
    if file == nil or file == "" then return end

    if is_windows then
        if jianying ~= "" then
            os.execute('start "" "' .. jianying .. '"')
        end
        os.execute('explorer /select,"' .. file:gsub("/", "\\") .. '"')
    else
        if jianying ~= "" then
            os.execute('open "' .. jianying .. '"')
        else
            os.execute('open -a "VideoFusion-macOS"')
        end
        os.execute('open -R "' .. file .. '"')
    end
end

function script_load(settings)
    obs.obs_frontend_add_event_callback(open_after_record)
end
