-- Clicking an entry to focus it triggers a delayed word lookup, so focus it on Return instead.
local M = {}
local ax = require("hs.axuielement")
local BUNDLE = "com.apple.Dictionary"
local RETURN, ENTER = 36, 76

local function findWebArea(el, depth)
  if not el or depth > 8 then return nil end
  local role = el:attributeValue("AXRole")
  if role == "AXWebArea" then return el end
  if role == "AXTable" or role == "AXToolbar" then return nil end
  for _, child in ipairs(el:attributeValue("AXChildren") or {}) do
    local found = findWebArea(child, depth + 1)
    if found then return found end
  end
end

local function focusEntry()
  local app = hs.application.frontmostApplication()
  if not app or app:bundleID() ~= BUNDLE then return end
  local web = findWebArea(ax.applicationElement(app):attributeValue("AXFocusedWindow"), 0)
  if web then web:setAttributeValue("AXFocused", true) end
end

local function inSearchField()
  local app = hs.application.frontmostApplication()
  if not app or app:bundleID() ~= BUNDLE then return false end
  local f = ax.applicationElement(app):attributeValue("AXFocusedUIElement")
  return f ~= nil and f:attributeValue("AXSubrole") == "AXSearchField"
end

M.tap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(e)
  local key = e:getKeyCode()
  if (key == RETURN or key == ENTER) and e:getFlags():containExactly({}) and inSearchField() then
    M.timer = hs.timer.doAfter(0.2, focusEntry) -- let the lookup finish first
  end
  return false
end)

M.watcher = hs.application.watcher.new(function(_, event, app)
  if not app or app:bundleID() ~= BUNDLE then return end
  if event == hs.application.watcher.activated then M.tap:start()
  elseif event == hs.application.watcher.deactivated or event == hs.application.watcher.terminated then M.tap:stop() end
end)
M.watcher:start()

local front = hs.application.frontmostApplication()
if front and front:bundleID() == BUNDLE then M.tap:start() end

return M
