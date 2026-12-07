return
{
  "olimorris/codecompanion.nvim",
  opts = {
    display = {
      chat = {
        intro_message = "LLM Chat Window - Press ? for options",
        window = {
          layout = "vertical",
          position = "right",
          width = 0.3
        },
      }
    },
    adapters = {
      http = {
        openai_compatible = function()
          return require("codecompanion.adapters").extend("openai_compatible", {
            formatted_name = "DMR",
            env = {
              url = os.getenv("CODECOMPANION_URL")
            },
            handlers = {
              form_messages = function(self, messages)
                local system_content = {}
                local other_messages = {}
                -- 1. Separate system messages from everything else
                for _, msg in ipairs(messages) do
                  if msg.role == "system" then
                    table.insert(system_content, msg.content)
                  else
                    table.insert(other_messages, msg)
                  end
                end
                local final_messages = {}
                -- 2. If there are system messages, merge them into ONE message at the top
                if #system_content > 0 then
                  table.insert(final_messages, {
                    role = "system",
                    content = table.concat(system_content, "\n\n"),
                  })
                end
                -- 3. Append all the user/assistant messages
                for _, msg in ipairs(other_messages) do
                  table.insert(final_messages, msg)
                end
                -- 4. Pass the cleaned messages to the standard openai_compatible handler
                local openai_compatible = require "codecompanion.adapters.http.openai_compatible"
                return openai_compatible.handlers.form_messages(self, final_messages)
              end,
              parse_message_meta = function(_, data)
                local extra = data.extra
                if extra and extra.reasoning_content then
                  data.output.reasoning = { content = extra.reasoning_content }
                  if data.output.content == "" then
                    data.output.content = nil
                  end
                end
                return data
              end,
            },
          })
        end,
      },
    },
    interactions = {
      chat = {
        roles = {
          llm = "󰇅 LLM",
          user = " You",
        },
        adapter = {
          name = "openai_compatible",
          model = os.getenv("CODECOMPANION_MODEL")
        }
      },
      inline = {
        adapter = {
          name = "openai_compatible",
          model = os.getenv("CODECOMPANION_MODEL")
        }
      },
    },
  },
  init = function()
    require("config.fidget"):init()
  end,
}
