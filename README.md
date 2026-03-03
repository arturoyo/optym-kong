# optym-kong

OPTYM plugin for [Kong Gateway](https://konghq.com/) — intelligent LLM routing & cost optimization.

## What it does

A Kong plugin that intercepts AI/LLM requests and routes them through OPTYM for automatic cost optimization. OPTYM selects the best model for each request based on quality, cost, and latency.

**Fail-open by design**: if OPTYM is unreachable, requests pass through to the upstream as normal.

## Installation

```bash
luarocks install optym-kong
```

Or add to your Kong `kong.conf`:

```
plugins = bundled,optym
```

## Configuration

Enable the plugin on a service or route:

```bash
curl -X POST http://localhost:8001/services/my-llm-service/plugins \
  --data "name=optym" \
  --data "config.api_key=opty_live_your_key_here"
```

Or via declarative config (`kong.yml`):

```yaml
plugins:
  - name: optym
    service: my-llm-service
    config:
      api_key: opty_live_your_key_here
      base_url: https://api.optym.pro/v1  # optional
      timeout: 30                          # optional, seconds
```

## Parameters

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| `config.api_key` | Yes | — | Your OPTYM API key (stored encrypted) |
| `config.base_url` | No | `https://api.optym.pro/v1` | OPTYM API endpoint |
| `config.timeout` | No | `30` | Request timeout in seconds |

## How it works

```
Client → Kong Gateway → [OPTYM Plugin] → OPTYM API → Best Provider
                              ↓ (fallback)
                        Kong upstream
```

### Plugin phases

- **access**: Intercepts the request, forwards to OPTYM, returns the optimized response
- **log**: Records OPTYM routing metadata for Kong analytics

## License

MIT
