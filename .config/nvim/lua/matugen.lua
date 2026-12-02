 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#11140e',
    base01 = '#1d2119',
    base02 = '#282b24',
    base03 = '#8c9382',
    base04 = '#c2c9b7',
    base05 = '#e1e4d8',
    base06 = '#e1e4d8',
    base07 = '#e1e4d8',
    base08 = '#ffb4ab',
    base09 = '#6fd8c4',
    base0A = '#b6ce9e',
    base0B = '#9fd671',
    base0C = '#6fd8c4',
    base0D = '#9fd671',
    base0E = '#b6ce9e',
    base0F = '#d2ebb8',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#e1e4d8',          bg = '#11140e' })
  hi('TelescopeBorder',         { fg = '#8c9382',             bg = '#11140e' })
  hi('TelescopePromptNormal',   { fg = '#e1e4d8',          bg = '#11140e' })
  hi('TelescopePromptBorder',   { fg = '#8c9382',             bg = '#11140e' })
  hi('TelescopePromptPrefix',   { fg = '#9fd671',             bg = '#11140e' })
  hi('TelescopePromptCounter',  { fg = '#c2c9b7',  bg = '#11140e' })
  hi('TelescopePromptTitle',    { fg = '#11140e',             bg = '#9fd671' })
  hi('TelescopePreviewTitle',   { fg = '#11140e',             bg = '#b6ce9e' })
  hi('TelescopeResultsTitle',   { fg = '#11140e',             bg = '#6fd8c4' })
  hi('TelescopeSelection',      { fg = '#e1e4d8',          bg = '#282b24' })
  hi('TelescopeSelectionCaret', { fg = '#9fd671',             bg = '#282b24' })
  hi('TelescopeMatching',       { fg = '#9fd671',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#e1e4d8',          bg = '#11140e' })
  hi('MiniPickBorder',         { fg = '#8c9382',             bg = '#11140e' })
  hi('MiniPickPrompt',   { fg = '#e1e4d8',          bg = '#11140e' })
  hi('MiniPickPromptPrefix',   { fg = '#9fd671',             bg = '#11140e' })
  hi('MiniPickBorderText',    { fg = '#11140e',             bg = '#9fd671' })
  hi('MiniPickMatchCurrent',      { fg = '#e1e4d8',          bg = '#282b24' })
  hi('MiniPickPromptCaret', { fg = '#9fd671',             bg = '#282b24' })
  hi('MiniPickMatchRanges',       { fg = '#9fd671',             bold = true })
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
