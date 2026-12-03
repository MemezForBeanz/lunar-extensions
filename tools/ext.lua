-- Run Lunar's `ext` commands (core.lib.Marketplace.Cli) from a Lunar source checkout,
-- with plain LuaJIT. CI sets LUA_PATH to <lunar>/src/lua/?.lua.
os.exit(require("core.lib.Marketplace.Cli").main(arg))
