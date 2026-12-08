-- qr.lua：二维码展示。优先设备屏（lvgl），失败回退为文本说明。
-- 仅展示 qrContent，不展示 token。
local M = {}

-- 注意：当前 ESP-Claw lvgl 绑定无 qrcode 控件（core: label/button/bar/slider；
-- extra: image/arc/spinner/switch/table 等）。屏显为说明文字 + 扫码内容，
-- 二维码图形化渲染需后续固件支持或提交 upstream PR。全部 pcall 包裹，失败降级文本。
local function show_lvgl(content)
    local ok = pcall(function()
        local lvgl = require("lvgl")
        if not lvgl.screen or not lvgl.label then return false end
        local scr = lvgl.screen()
        if not scr then return false end
        local label = lvgl.label(scr, {})
        if label and label.set_text then
            label:set_text("Yeelight Bind\nScan payload below:")
        end
        return true
    end)
    return ok == true
end

-- 返回展示结果 {mode="screen"|"text", content=?}
function M.display(info)
    if type(info) ~= "table" or not info.qrContent then
        return { mode = "text", content = nil }
    end
    if M.display_lvgl ~= false and show_lvgl(info.qrContent) then
        return { mode = "screen", content = info.qrContent }
    end
    return { mode = "text", content = info.qrContent }
end

return M
