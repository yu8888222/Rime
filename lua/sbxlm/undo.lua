-- Ctrl+Z 撤销上一个输入动作
-- 场景1：编码还在输入中（未上屏）→ 删除最后一个编码字符，退一步
-- 场景2：文字已上屏 → 撤销上一个上屏的段（clear_previous_segment）
-- 两者都无可撤销时放行按键，让应用程序自己处理 Ctrl+Z

local rime = require "sbxlm.lib"

local this = {}

---@param env Env
function this.init(env)
end

---@param key_event KeyEvent
---@param env Env
function this.func(key_event, env)
  -- 只处理按下事件
  if key_event:release() then
    return rime.process_results.kNoop
  end
  -- 只处理 Ctrl+Z，排除带 Shift/Alt/Win/Caps 的组合
  if not key_event:ctrl() or key_event:shift() or key_event:alt()
      or key_event:super() or key_event:caps() then
    return rime.process_results.kNoop
  end
  if key_event.keycode ~= 0x5A then -- Z 键
    return rime.process_results.kNoop
  end

  local context = env.engine.context
  -- 正在输入：删除最后一个编码字符（撤销一步）
  if context:is_composing() and context:pop_input(1) then
    return rime.process_results.kAccepted
  end
  -- 刚上屏过：撤销上一个上屏的段
  if context:clear_previous_segment() then
    return rime.process_results.kAccepted
  end
  -- 无可撤销内容：放行给应用程序
  return rime.process_results.kNoop
end

return this
