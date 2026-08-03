local fennel = require("fennel")
table.insert(package.loaders or package.searchers, fennel.make_searcher({ correlate = true }))
require("game")
