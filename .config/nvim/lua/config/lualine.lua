local tncolors = require("tokyonight.colors").styles.moon

-- Colors
local colors = {
  BLACK = '#000000',
  BG = tncolors.bg_dark,
  SECTION_BG = tncolors.bg_highlight,
  YELLOW = '#f1fa8c',
  CYAN = '#8be9fd',
  GREEN = '#50fa7b',
  ORANGE = '#ffb86c',
  MAGENTA = '#ff79c6',
  BLUE = '#8be9fd',
  RED = '#ff5555'
}

-- Function to get the color associated with the current mode in Vim
local function get_mode_color()
  -- Define a table mapping modes to their associated colors
  local mode_color = {
    n = colors.CYAN,
    i = colors.GREEN,
    c = colors.ORANGE,
    V = colors.MAGENTA,
    [''] = colors.MAGENTA,
    v = colors.MAGENTA,
    R = colors.RED
  }

  local color = mode_color[vim.fn.mode()]

  if color == nil then color = colors.RED end

  return color
end

-- Condition: Hide in width (only show the statusline when the window width is greater than 80)
-- This ensures that the statusline will only appear if the current window width exceeds 80 characters.
local function min_width(w, invert)
  local invert = invert or false

  return function()
    local width = vim.fn.winwidth(0) -- 'winwidth(0)' returns the current window width
    if invert then return width < w else return width > w end
  end
end

-- Config
local config = {
  options = {
    refresh = {
      statusline = 100,
    },
    component_separators = '',
    section_separators = '',
    theme = {
      normal = {
        c = {
          fg = colors.FG,
          bg = colors.BG,
        },
      },
      inactive = {
        c = {
          fg = colors.FG,
          bg = colors.BG,
        },
      }, -- Simplified inactive theme
    },
  },
  sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {},
    lualine_x = {},
    lualine_y = {},
    lualine_z = {},
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {
      {
        'filename',
        path = 0,
        color = { fg = colors.FG },
        symbols = {
          modified = '',
          readonly = '󰌾',
        },
      },
    },
    lualine_x = {
      {
        'location',
        color = { fg = colors.FG }
      }
    },
    lualine_y = {},
    lualine_z = {},
  },
}

-- Helper functions
local function ins_left(component)
  table.insert(config.sections.lualine_c, component)
end

local function ins_right(component)
  table.insert(config.sections.lualine_x, component)
end

-- LEFT
ins_left {
  'mode',
  color = function()
    local mode_color = get_mode_color()
    return {
      fg = colors.BG,
      bg = mode_color,
      gui = 'bold',
    }
  end,
  fmt = function(mode)
    if min_width(80)() then return mode else return " " end
  end,
  padding = { left = 1, right = 1 },
  margin = 0
}

ins_left {
  'filename',
  path = 0,
  padding = { left = 1, right = 1 },
  color = function()
    local color = colors.SECTION_BG
    local fgcolor = nil
    local is_even = os.date("%S") % 2 == 0

    if vim.bo.readonly and is_even then
      color = colors.RED
      fgcolor = '#ffffff'
    end

    return {
      fg = fgcolor,
      bg = color
    }
  end,
  symbols = {
    modified = '',
    readonly = '󰌾',
  },
  separator = { left = '' },
  cond = min_width(60)
}

ins_left {
  'branch',
  icon = { '󰊢',
    color = function()
      local color = colors.RED
      local git_status = vim.b.gitsigns_status_dict
      if not git_status then
        color = colors.SECTION_BG
      end
      return {
        fg = color,
      }
    end
  },
  fmt = function(branch)
    if not min_width(120)() or branch == '' or branch == nil then
      return ' '
    end

    return branch
  end,
  color = function()
    local color = nil
    local git_status = vim.b.gitsigns_status_dict
    if not git_status then
      color = colors.SECTION_BG
    end
    return {
      fg = color,
    }
  end,
  separator = { left = '' }
}

ins_left {
  'diff',
  symbols = { added = ' ', modified = ' ', removed = ' ' },
  cond = min_width(120)
}

ins_left {
  'diagnostics',
  symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' },
  color = {
    bg = colors.SECTION_BG
  },
  separator = { left = '', right = '' }
}

-- RIGHT
ins_right {
  function()
    local is_even = os.date("%S") % 2 == 0
    if is_even then return '' else return '󰝥' end
  end,
  color = {
    fg = colors.RED,
    gui = 'bold',
  },
  cond = function()
    return vim.fn.reg_recording() ~= ''
  end,
}

ins_right {
  'filetype',
  fmt = function(ft)
    if min_width(100)() then return ft else return " " end
  end,
  color = { bg = colors.SECTION_BG },
  separator = { left = '' }
}


ins_right {
  'lsp_status',
  icon = '',
  padding = { right = 1 },
  color = { bg = colors.BG },
  separator = { left = '' },
  cond = min_width(120)
}

ins_right { 'location', color = { bg = colors.SECTION_BG }, separator = { left = '' } }

require('lualine').setup(config)
