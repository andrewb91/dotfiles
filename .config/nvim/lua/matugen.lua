 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#12140f',
    base01 = '#1e201a',
    base02 = '#292b25',
    base03 = '#8e9383',
    base04 = '#c4c8b8',
    base05 = '#e3e3da',
    base06 = '#e3e3da',
    base07 = '#e3e3da',
    base08 = '#ffb4ab',
    base09 = '#79d8b7',
    base0A = '#bccca5',
    base0B = '#acd380',
    base0C = '#79d8b7',
    base0D = '#acd380',
    base0E = '#bccca5',
    base0F = '#d8e8bf',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#e3e3da',          bg = '#12140f' })
  hi('TelescopeBorder',         { fg = '#8e9383',             bg = '#12140f' })
  hi('TelescopePromptNormal',   { fg = '#e3e3da',          bg = '#12140f' })
  hi('TelescopePromptBorder',   { fg = '#8e9383',             bg = '#12140f' })
  hi('TelescopePromptPrefix',   { fg = '#acd380',             bg = '#12140f' })
  hi('TelescopePromptCounter',  { fg = '#c4c8b8',  bg = '#12140f' })
  hi('TelescopePromptTitle',    { fg = '#12140f',             bg = '#acd380' })
  hi('TelescopePreviewTitle',   { fg = '#12140f',             bg = '#bccca5' })
  hi('TelescopeResultsTitle',   { fg = '#12140f',             bg = '#79d8b7' })
  hi('TelescopeSelection',      { fg = '#e3e3da',          bg = '#292b25' })
  hi('TelescopeSelectionCaret', { fg = '#acd380',             bg = '#292b25' })
  hi('TelescopeMatching',       { fg = '#acd380',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#e3e3da',          bg = '#12140f' })
  hi('MiniPickBorder',         { fg = '#8e9383',             bg = '#12140f' })
  hi('MiniPickPrompt',   { fg = '#e3e3da',          bg = '#12140f' })
  hi('MiniPickPromptPrefix',   { fg = '#acd380',             bg = '#12140f' })
  hi('MiniPickBorderText',    { fg = '#12140f',             bg = '#acd380' })
  hi('MiniPickMatchCurrent',      { fg = '#e3e3da',          bg = '#292b25' })
  hi('MiniPickPromptCaret', { fg = '#acd380',             bg = '#292b25' })
  hi('MiniPickMatchRanges',       { fg = '#acd380',             bold = true })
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
