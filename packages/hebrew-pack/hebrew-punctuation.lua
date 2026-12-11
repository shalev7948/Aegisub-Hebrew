-- Hebrew punctuation fix for Aegisub
-- Wraps every Hebrew line (split at \N) in RLM marks (U+200F), so that
-- punctuation such as "!" or "." shows at the end of the sentence
-- (on the left) in the video preview, in the saved file and in players.
-- Running it again does not add extra marks.

script_name = "תיקון פיסוק עברית"
script_description = "מוסיף סימני כיוון (RLM) לשורות בעברית כדי שהפיסוק יופיע במקום הנכון"
script_author = "Aegisub Hebrew"
script_version = "1.0"

local RLM = "\226\128\143" -- U+200F in UTF-8

local function has_hebrew(s)
  -- Hebrew block U+0590..U+05FF: UTF-8 lead byte 0xD6 or 0xD7
  return s:find("[\214\215][\128-\191]") ~= nil
end

local function strip_edges(s)
  while s:sub(1, #RLM) == RLM do s = s:sub(#RLM + 1) end
  while #s >= #RLM and s:sub(-#RLM) == RLM do s = s:sub(1, -#RLM - 1) end
  return s
end

local function wrap(seg)
  if not has_hebrew(seg) then return seg end
  return RLM .. strip_edges(seg) .. RLM
end

local function fix_text(text)
  local out, pos = {}, 1
  while true do
    local a, b = text:find("\\[Nn]", pos)
    if not a then break end
    out[#out + 1] = wrap(text:sub(pos, a - 1))
    out[#out + 1] = text:sub(a, b)
    pos = b + 1
  end
  out[#out + 1] = wrap(text:sub(pos))
  return table.concat(out)
end

local function fix_lines(subs, indices)
  local changed = 0
  for _, i in ipairs(indices) do
    local line = subs[i]
    if line.class == "dialogue" then
      local new = fix_text(line.text)
      if new ~= line.text then
        line.text = new
        subs[i] = line
        changed = changed + 1
      end
    end
  end
  return changed
end

local function fix_all(subs)
  local idx = {}
  for i = 1, #subs do
    if subs[i].class == "dialogue" then idx[#idx + 1] = i end
  end
  fix_lines(subs, idx)
  aegisub.set_undo_point("תיקון פיסוק עברית (כל השורות)")
end

local function fix_selected(subs, sel)
  fix_lines(subs, sel)
  aegisub.set_undo_point("תיקון פיסוק עברית (שורות נבחרות)")
  return sel
end

aegisub.register_macro("תיקון פיסוק עברית/כל השורות", script_description, fix_all)
aegisub.register_macro("תיקון פיסוק עברית/שורות נבחרות", script_description, fix_selected)
