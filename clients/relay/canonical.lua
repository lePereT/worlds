-- Canonical finite-data transport. Content digests live in relay.digest.
--
-- Mechanical bootstrap support only. This module knows no Relay or Worlds semantics.

local M = {}

-- Canonical transport for plain finite Lua data.
--
-- Canonical map keys are deliberately narrow: strings and exact integers.
-- Values may recursively contain nil, booleans, exact integers, strings and
-- plain finite tables. This keeps transport identity independent of host table
-- identity or tostring formatting.

local Canonical = {}

local function plain_table(value)
    return type(value) == 'table' and getmetatable(value) == nil
end

local function exact_integer(value)
    return type(value) == 'number'
        and value % 1 == 0
        and math.abs(value) <= 9007199254740991
end

local function canonical_key(key)
    local kind = type(key)
    if kind == 'string' then
        return 's', key
    end
    if kind == 'number' then
        assert(exact_integer(key),
            'canonical transport table key must be an exact integer')
        if key == 0 then
            key = 0 -- normalise negative zero
        end
        return 'i', string.format('%.0f', key)
    end
    error('canonical transport table keys must be strings or exact integers', 3)
end

local function keys(value)
    local out = {}
    for key in pairs(value) do
        local kind, text = canonical_key(key)
        out[#out + 1] = { key = key, kind = kind, text = text }
    end
    table.sort(out, function(a, b)
        if a.kind ~= b.kind then
            return a.kind < b.kind
        end
        if a.kind == 'i' then
            return tonumber(a.text) < tonumber(b.text)
        end
        return a.text < b.text
    end)
    return out
end

local function encode_into(value, out, seen)
    local kind = type(value)
    if kind == 'nil' then
        out[#out + 1] = 'z'
    elseif kind == 'boolean' then
        out[#out + 1] = value and 'T' or 'F'
    elseif kind == 'number' then
        assert(exact_integer(value),
            'canonical transport only carries exact integers')
        if value == 0 then
            value = 0 -- Lua regards 0 and -0.0 as the same value.
        end
        out[#out + 1] = 'i' .. string.format('%.0f', value) .. ';'
    elseif kind == 'string' then
        out[#out + 1] = 's' .. #value .. ':' .. value
    elseif kind == 'table' then
        assert(plain_table(value), 'canonical transport requires plain finite data')
        assert(not seen[value], 'canonical transport data must be acyclic')
        seen[value] = true
        local ordered = keys(value)
        out[#out + 1] = 't' .. #ordered .. '{'
        for _, item in ipairs(ordered) do
            encode_into(item.key, out, seen)
            encode_into(value[item.key], out, seen)
        end
        out[#out + 1] = '}'
        seen[value] = nil
    else
        error('canonical transport cannot encode ' .. kind, 3)
    end
end

function Canonical.encode(value)
    local out = {}
    encode_into(value, out, {})
    return table.concat(out)
end

local function parser(bytes)
    local index = 1

    local function take(count)
        local value = bytes:sub(index, index + count - 1)
        assert(#value == count, 'truncated canonical bytes')
        index = index + count
        return value
    end

    local function number_until(marker)
        local stop = assert(bytes:find(marker, index, true),
            'truncated canonical integer')
        local text = bytes:sub(index, stop - 1)
        index = stop + 1
        assert(text:match('^-?%d+$'), 'invalid canonical integer')
        assert(text ~= '-0', 'noncanonical negative zero')
        local value = assert(tonumber(text), 'canonical integer outside host range')
        assert(exact_integer(value), 'canonical integer outside exact host range')
        return value
    end

    local decode
    decode = function()
        local tag = take(1)
        if tag == 'z' then
            return nil
        end
        if tag == 'T' then
            return true
        end
        if tag == 'F' then
            return false
        end
        if tag == 'i' then
            return number_until(';')
        end
        if tag == 's' then
            local count = number_until(':')
            assert(count >= 0, 'negative canonical string size')
            return take(count)
        end
        if tag == 't' then
            local count = number_until('{')
            assert(count >= 0, 'negative canonical table size')
            local value = {}
            for _ = 1, count do
                local key = decode()
                assert(key ~= nil, 'nil canonical table key')
                canonical_key(key)
                assert(value[key] == nil, 'duplicate canonical table key')
                value[key] = decode()
            end
            assert(take(1) == '}', 'malformed canonical table')
            return value
        end
        error('invalid canonical transport tag ' .. tostring(tag), 2)
    end

    return function()
        local value = decode()
        assert(index == #bytes + 1, 'trailing canonical bytes')
        return value
    end
end

function Canonical.decode(bytes)
    assert(type(bytes) == 'string', 'canonical bytes required')
    return parser(bytes)()
end

M.encode = Canonical.encode
M.decode = Canonical.decode
function M.copy(value) return Canonical.decode(Canonical.encode(value)) end

return M
