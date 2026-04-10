# authinfo.nvim

Lazy-load GPG-encrypted authinfo files.

## Install

```lua
-- install
vim.pack.add({ { src = "https://github.com/zhafacai/authinfo.nvim" } })
```

## Setup

```lua
-- setup
require("authinfo").setup()
-- optional: custom path
require("authinfo").setup({ path = "/path/to/authinfo.gpg" })
```

## Usage

```lua
-- access secrets by key
local secret = AUTHINFO["api.opencode.ai"]["password"]

-- machine foo login bar password baz 
-- -> AUTHINFO["foo"] = { login = "bar", password = "baz" }
```
