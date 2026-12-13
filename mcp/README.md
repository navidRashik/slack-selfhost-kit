# Connect Claude to your Rocket.Chat account

Each person uses their own token, so Claude sees only what they can see.
Read-only unless you set `RC_ALLOW_WRITE=1`. Needs Python 3.

1. In Rocket.Chat: avatar > My Account > Personal Access Tokens. Create one and
   copy the token and your user ID.
2. Download `rocketchat_mcp.py` from this folder.
3. macOS: store the token in the Keychain (it prompts for the value):

   ```bash
   security add-generic-password -s rocketchat-mcp -a YOUR_USER_ID -w
   ```

4. Claude Code:

   ```bash
   claude mcp add rocketchat --scope user \
     -e RC_URL=https://chat.yourdomain.com -e RC_USER_ID=YOUR_USER_ID \
     -- python3 /full/path/rocketchat_mcp.py
   ```

   Claude Desktop (Settings > Developer > Edit Config):

   ```json
   {"mcpServers": {"rocketchat": {
     "command": "python3",
     "args": ["/full/path/rocketchat_mcp.py"],
     "env": {"RC_URL": "https://chat.yourdomain.com", "RC_USER_ID": "YOUR_USER_ID"}
   }}}
   ```

Windows/Linux: add `"RC_TOKEN"` to the env block (stored in plain text).
Lost a laptop? Delete the token in Rocket.Chat.
