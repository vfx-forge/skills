# VFX Forge skills

Skills for working with VFX Forge in Roblox Studio through its MCP server (`https://mcp.zili.dev/forge`).

- `vfx-forge`: how to use the MCP tools: effects, the Asset Lab, shaders, the library, themes and Studio permissions.
- `crafting-forge-vfx`: building and fixing effects: meshes, beams, lightning, particles, light and camera.
- `crafting-forge-textures`: making textures, flipbooks and meshes for effects.

## Install

Claude Code. The plugin adds the skills and the MCP server, and a notification when Studio waits for a permission:

```
/plugin marketplace add vfx-forge/skills
/plugin install vfx-forge@vfx-forge
```

Turn on auto-update for the marketplace in `/plugin` (Marketplaces tab) to get new versions as they are pushed.

Codex:

```
codex plugin marketplace add vfx-forge/skills
codex plugin add vfx-forge@vfx-forge
```

Trust the plugin's hook in `/hooks` if you want the notification. Update with `codex plugin marketplace upgrade`.

If you added the VFX Forge MCP server by hand before, you can remove that entry: the plugin connects it.

Any agent that reads skills, through the skills CLI. This installs the skills only: add the MCP server `https://mcp.zili.dev/forge` to your agent by hand.

```
npx skills add vfx-forge/skills
```

Claude apps (claude.ai, Desktop): download `zips/<skill>.zip` for each skill, then upload it under Settings > Capabilities > Skills. Add the MCP server as a custom connector with the URL above.

Other agents: copy `plugins/vfx-forge/skills/<skill>/` into the agent's skills folder (often `~/.agents/skills/`) and add the MCP server by hand.

## License

See `LICENSE`.
