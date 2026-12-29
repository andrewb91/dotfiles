 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#141829',
    base01 = '#1b2137',
    base02 = '#222944',
    base03 = '#616571',
    base04 = '#afb0b6',
    base05 = '#f2f2f3',
    base06 = '#f2f2f3',
    base07 = '#f2f2f3',
    base08 = '#fd4663',
    base09 = '#b766cc',
    base0A = '#825cd6',
    base0B = '#6781e4',
    base0C = '#d896e9',
    base0D = '#93a5ec',
    base0E = '#b096e9',
    base0F = '#cfbef4',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#f2f2f3',          bg = '#141829' })
  hi('TelescopeBorder',         { fg = '#616571',             bg = '#141829' })
  hi('TelescopePromptNormal',   { fg = '#f2f2f3',          bg = '#141829' })
  hi('TelescopePromptBorder',   { fg = '#616571',             bg = '#141829' })
  hi('TelescopePromptPrefix',   { fg = '#6781e4',             bg = '#141829' })
  hi('TelescopePromptCounter',  { fg = '#afb0b6',  bg = '#141829' })
  hi('TelescopePromptTitle',    { fg = '#141829',             bg = '#6781e4' })
  hi('TelescopePreviewTitle',   { fg = '#141829',             bg = '#825cd6' })
  hi('TelescopeResultsTitle',   { fg = '#141829',             bg = '#b766cc' })
  hi('TelescopeSelection',      { fg = '#f2f2f3',          bg = '#222944' })
  hi('TelescopeSelectionCaret', { fg = '#6781e4',             bg = '#222944' })
  hi('TelescopeMatching',       { fg = '#6781e4',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#f2f2f3',          bg = '#141829' })
  hi('MiniPickBorder',         { fg = '#616571',             bg = '#141829' })
  hi('MiniPickPrompt',   { fg = '#f2f2f3',          bg = '#141829' })
  hi('MiniPickPromptPrefix',   { fg = '#6781e4',             bg = '#141829' })
  hi('MiniPickBorderText',    { fg = '#141829',             bg = '#6781e4' })
  hi('MiniPickMatchCurrent',      { fg = '#f2f2f3',          bg = '#222944' })
  hi('MiniPickPromptCaret', { fg = '#6781e4',             bg = '#222944' })
  hi('MiniPickMatchRanges',       { fg = '#6781e4',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
