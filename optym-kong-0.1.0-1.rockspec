package = "optym-kong"
version = "0.1.0-1"

source = {
  url = "git+https://github.com/arturoyo/optym-kong.git",
  tag = "v0.1.0",
}

description = {
  summary = "OPTYM plugin for Kong Gateway — intelligent LLM routing & cost optimization",
  homepage = "https://optym.pro",
  license = "MIT",
}

dependencies = {
  "lua >= 5.1",
}

build = {
  type = "builtin",
  modules = {
    ["kong.plugins.optym.handler"] = "kong/plugins/optym/handler.lua",
    ["kong.plugins.optym.schema"] = "kong/plugins/optym/schema.lua",
  },
}
