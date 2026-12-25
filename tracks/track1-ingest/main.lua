-- Track 1 (ingest) — baseline entry, Lua 5.4, stock PUC Lua only.
--
-- Reads requests.log from the data directory and reports, per endpoint
-- and per hour: request count, p50 / p95 / p99 latency, and the 5xx
-- error rate. Pure interpreter-level Lua: no C modules, no FFI, no
-- subprocesses.
--
-- Data directory: `--data <dir>` argument, else the global `data_dir`
-- the harness examples use, else ".".
-- Line shape (from the event page sample):
--   2026-10-30T18:00:00.000000Z GET /v2/invoices/count 200 33249
--   timestamp  method  path  status  latency
--
-- The exact output contract lands with the official references on
-- 27 January 2027; the summary format below is deterministic and
-- sorted so it can be matched line for line when the contract is read.

local data_dir = data_dir -- harness global, may be nil
do
  local i = 1
  while arg and arg[i] do
    if arg[i] == "--data" and arg[i + 1] then
      data_dir = arg[i + 1]
      i = i + 1
    end
    i = i + 1
  end
end
data_dir = data_dir or "."

local f = assert(io.open(data_dir .. "/requests.log", "rb"))
local data = f:read("a")
f:close()

-- hours["YYYY-MM-DDTHH"][endpoint] = { latencies..., e = error count }
local hours = {}
local tonumber = tonumber

for hour, ep, s, lat in data:gmatch("(%d%d%d%d%-%d%d%-%d%dT%d%d)%S* %u+ (%S+) (%d)%d%d (%d+)\n") do
  local eps = hours[hour]
  if not eps then eps = {}; hours[hour] = eps end
  local g = eps[ep]
  if not g then g = { e = 0 }; eps[ep] = g end
  g[#g + 1] = tonumber(lat)
  if s == "5" then g.e = g.e + 1 end
end

local function pct(sorted, p)
  local n = #sorted
  if n == 0 then return 0 end
  local rank = math.ceil(p / 100 * n)
  if rank < 1 then rank = 1 end
  return sorted[rank]
end

local hour_keys = {}
for h in pairs(hours) do hour_keys[#hour_keys + 1] = h end
table.sort(hour_keys)

local out = {}
for _, h in ipairs(hour_keys) do
  local eps = hours[h]
  local ep_keys = {}
  for e in pairs(eps) do ep_keys[#ep_keys + 1] = e end
  table.sort(ep_keys)
  for _, e in ipairs(ep_keys) do
    local g = eps[e]
    table.sort(g)
    local n = #g
    out[#out + 1] = string.format(
      "%s:00:00Z %s count=%d p50=%d p95=%d p99=%d err=%.4f",
      h, e, n, pct(g, 50), pct(g, 95), pct(g, 99), n > 0 and (g.e / n) or 0)
  end
end

io.write(table.concat(out, "\n"))
if #out > 0 then io.write("\n") end
