 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#15162e',
    base01 = '#20213d',
    base02 = '#27284a',
    base03 = '#5e6289',
    base04 = '#a5a7c6',
    base05 = '#ece9f4',
    base06 = '#ece9f4',
    base07 = '#ece9f4',
    base08 = '#ed8296',
    base09 = '#a0ddc0',
    base0A = '#b3b8ed',
    base0B = '#f7e9a8',
    base0C = '#96e9c1',
    base0D = '#f4e18a',
    base0E = '#969de9',
    base0F = '#bec3f4',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#ece9f4',          bg = '#15162e' })
  hi('TelescopeBorder',         { fg = '#5e6289',             bg = '#15162e' })
  hi('TelescopePromptNormal',   { fg = '#ece9f4',          bg = '#15162e' })
  hi('TelescopePromptBorder',   { fg = '#5e6289',             bg = '#15162e' })
  hi('TelescopePromptPrefix',   { fg = '#f7e9a8',             bg = '#15162e' })
  hi('TelescopePromptCounter',  { fg = '#a5a7c6',  bg = '#15162e' })
  hi('TelescopePromptTitle',    { fg = '#15162e',             bg = '#f7e9a8' })
  hi('TelescopePreviewTitle',   { fg = '#15162e',             bg = '#b3b8ed' })
  hi('TelescopeResultsTitle',   { fg = '#15162e',             bg = '#a0ddc0' })
  hi('TelescopeSelection',      { fg = '#ece9f4',          bg = '#27284a' })
  hi('TelescopeSelectionCaret', { fg = '#f7e9a8',             bg = '#27284a' })
  hi('TelescopeMatching',       { fg = '#f7e9a8',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#ece9f4',          bg = '#15162e' })
  hi('MiniPickBorder',         { fg = '#5e6289',             bg = '#15162e' })
  hi('MiniPickPrompt',   { fg = '#ece9f4',          bg = '#15162e' })
  hi('MiniPickPromptPrefix',   { fg = '#f7e9a8',             bg = '#15162e' })
  hi('MiniPickBorderText',    { fg = '#15162e',             bg = '#f7e9a8' })
  hi('MiniPickMatchCurrent',      { fg = '#ece9f4',          bg = '#27284a' })
  hi('MiniPickPromptCaret', { fg = '#f7e9a8',             bg = '#27284a' })
  hi('MiniPickMatchRanges',       { fg = '#f7e9a8',             bold = true })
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
