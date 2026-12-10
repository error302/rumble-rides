# Kiro Setup — Blender Skills

Blender skills installed from [kevinbadi/blender-skills](https://github.com/kevinbadi/blender-skills)
(cloned to `C:\Users\user\Desktop\repos\blender-skills`) for use with Kiro.

## What was done

1. **Skills copied** to `.kiro/skills/` (project-level, 16 skills, each with `SKILL.md`):
   - *3D generation:* `image-to-3d`, `multi-image-to-3d` (require a Meshy API key)
   - *Camera animations:* `turntable`, `slow-zoom`, `dolly-rotate`, `crane-shot`,
     `dynamic-full-loop`, `perfect-loop` (require **ffmpeg** for video encoding)
   - *Blender automation:* `blender-toolkit` (geometry/materials/modifiers/Mixamo retargeting —
     NOTE: uses its own addon on port **9400**, separate from BlenderMCP on 9876)
   - *Polyhaven:* `polyhaven-hdri-showcase`, `polyhaven-material-swap`, `polyhaven-scene-builder`,
     `polyhaven-studio-setup`, `polyhaven-texture-apply` (plus `product-polish`, `threejs-export`)

2. **MCP configured** in `.kiro/settings/mcp.json`:
   - `blender` server → `blender-mcp.exe` (already installed at
     `C:\Users\user\AppData\Roaming\Python\Python314\Scripts\`), talking to the **same**
     BlenderMCP addon session (port **9876**) that Freebuff/opencode use.
   - This is the MCP the skills expect per the repo README
     ("Blender 5.x with blender-mcp addon, N-panel > BlenderMCP > Connect").

## Verify after restarting Kiro

1. Open this project in Kiro; check MCP panel shows `blender` connected
   (Blender must be open with the BlenderMCP addon server started — N-panel).
2. Trigger a skill naturally: "make a turntable of the Boulder Mobile" or
   "do a slow-zoom on the Slag Brother's face".
3. `blender-toolkit` is **installed and live** (2026-09-18): WebSocket server on
   `ws://127.0.0.1:9400/ws`, endpoint `/ws` (methods like `Object.list`, `Armature.list`,
   `Retargeting.autoMapBones`). After a Blender restart, re-start it via
   N-panel → Blender Toolkit → Start Server. Mixamo retargeting needs an armature rig first.

## Notes

- Renders from camera-animation skills go to `~/Desktop/Blender Videos/` (ProRes 4444).
- ffmpeg: `winget install ffmpeg` if the camera skills can't find it.
- For **user-level** (all-projects) skills instead, copy to `C:\Users\user\.kiro\skills\`.
