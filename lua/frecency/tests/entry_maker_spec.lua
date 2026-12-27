local EntryMaker = require "frecency.entry_maker"
local config = require "frecency.config"
local os_util = require "frecency.os_util"

describe("frecency.entry_maker", function()
  before_each(function()
    config.setup { disable_devicons = true, show_filter_column = false }
  end)

  after_each(function()
    config.setup {}
  end)

  it("displays a file relative to its workspace when workspace names share a prefix", function()
    local root = vim.fn.stdpath "state" --[[@as string]]
    local workspaces = { os_util.join_path(root, "project"), os_util.join_path(root, "project-docs") }
    local path = os_util.join_path(workspaces[2], "README.md")
    local entry_maker = EntryMaker.new():create(function(workspace)
      return function(filename)
        return (workspace and vim.fs.relpath(workspace, filename)) or filename
      end
    end, workspaces, "CWD")

    local entry = entry_maker { path = path, score = 1 }
    local display = entry.display(entry)
    assert.are.same("README.md", display)
  end)
end)
