package.path=os.getenv("WORLDS_DIR").."/src/?.lua;"..package.path
print("Worlds "..require("worlds").version)
