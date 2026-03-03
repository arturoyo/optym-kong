---
-- OPTYM Kong plugin configuration schema.
---

local typedefs = require("kong.db.schema.typedefs")

return {
  name = "optym",
  fields = {
    { consumer = typedefs.no_consumer },
    { protocols = typedefs.protocols_http },
    {
      config = {
        type = "record",
        fields = {
          {
            api_key = {
              type = "string",
              required = true,
              encrypted = true,
              description = "Your OPTYM API key",
            },
          },
          {
            base_url = {
              type = "string",
              default = "https://api.optym.pro/v1",
              description = "OPTYM API base URL",
            },
          },
          {
            timeout = {
              type = "number",
              default = 30,
              description = "Request timeout in seconds",
            },
          },
        },
      },
    },
  },
}
