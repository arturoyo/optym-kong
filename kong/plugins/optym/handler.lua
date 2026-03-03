---
-- OPTYM plugin for Kong Gateway
-- Routes AI/LLM requests through OPTYM for cost optimization.
--
-- Phases:
--   access: intercept request, call OPTYM, return response
--   log:    record routing metadata
---

local http = require("resty.http")
local cjson = require("cjson.safe")

local OptymHandler = {
  PRIORITY = 900,
  VERSION = "0.1.0",
}

--- Build the OPTYM request from the incoming Kong request.
local function build_optym_payload(body)
  local decoded = cjson.decode(body)
  if not decoded then
    return nil, "failed to decode request body"
  end
  return cjson.encode(decoded), nil
end

--- Call OPTYM API and return the response.
local function call_optym(conf, body)
  local httpc = http.new()
  httpc:set_timeout(conf.timeout * 1000)

  local res, err = httpc:request_uri(conf.base_url .. "/chat/completions", {
    method = "POST",
    body = body,
    headers = {
      ["Authorization"] = "Bearer " .. conf.api_key,
      ["Content-Type"] = "application/json",
    },
  })

  if not res then
    return nil, err
  end

  return res, nil
end

function OptymHandler:access(conf)
  -- Only handle POST requests
  if kong.request.get_method() ~= "POST" then
    return
  end

  -- Read the request body
  local body, err = kong.request.get_raw_body()
  if err or not body then
    kong.log.err("OPTYM: failed to read request body: ", err)
    return -- fail-open
  end

  -- Build payload
  local payload, build_err = build_optym_payload(body)
  if build_err then
    kong.log.err("OPTYM: ", build_err)
    return -- fail-open
  end

  -- Call OPTYM
  local res, call_err = call_optym(conf, payload)
  if call_err then
    kong.log.err("OPTYM: routing failed, falling back: ", call_err)
    return -- fail-open: let Kong proceed to upstream
  end

  if res.status ~= 200 then
    kong.log.err("OPTYM: API returned status ", res.status, ", falling back")
    return -- fail-open
  end

  -- Return OPTYM response directly to the client
  kong.response.set_header("X-Optym-Routed", "true")
  return kong.response.exit(res.status, res.body, {
    ["Content-Type"] = "application/json",
  })
end

function OptymHandler:log(conf)
  -- Log OPTYM routing metadata if available
  local routed = kong.response.get_header("X-Optym-Routed")
  if routed == "true" then
    kong.log.info("OPTYM: request routed through OPTYM")
  end
end

return OptymHandler
