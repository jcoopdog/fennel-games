local fennel = require("fennel")
debug.traceback = fennel.traceback
fennel.install()
fennel.dofile("main.fnl")
