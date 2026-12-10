-- main.lua for development mode

package.path = 'lib/?.lua;lib/?/init.lua;' .. package.path

local fennel = require("fennel")

debug.traceback = fennel.traceback

fennel.path = "?.fnl;?/init.fnl;src/?.fnl;src/?/init.fnl;lib/?.fnl;lib/?/init.fnl"
fennel["macro-path"] = "src/dev/?.fnlm;src/dev/?/init.fnlm"

local searcher = fennel["make-searcher"]({ correlate = true })
package.loaded["fennel-modules"] = {}

table.insert(package.loaders, function(name)
    local loader, extra = searcher(name)
    if type(loader) == "function" then
        package.loaded["fennel-modules"][name] = true
    end
    return loader, extra
end)

require("src.main")
