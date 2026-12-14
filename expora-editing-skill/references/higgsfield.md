# Higgsfield (AI generation via the Claude connector)

Higgsfield is not installed locally. It's a Claude connector: tools appear as `Higgsfield` tools (names like `generate_video`, `generate_image`, `upscale_image`, `upscale_video`, `remove_background`, `reframe`, `outpaint_image`, `generate_audio`, `list_voices`, `balance`, `estimate_video_cost`, `media_upload`, `jobs_wait`). If they are not available, tell the agent to enable the Higgsfield connector in Claude and sign in.

Higgsfield uses paid credits. Before any generation:
1. `balance` → tell the agent the credits available.
2. `estimate_video_cost` / `estimate_image_cost` → tell them the cost.
3. Get a clear yes. Then generate.

## Useful for real estate
| Job | Tool | Tip |
|---|---|---|
| Make a still listing photo move (slow push-in, drone-like drift, curtains moving) | `generate_video` with the photo as the start image | Prompt the camera motion only ("slow cinematic dolly in, steady, no new objects"). Reject results that change the room. |
| Low-res photo from owner/WhatsApp | `upscale_image` | Then use in Remotion or photos_to_video. |
| Low-quality video clip | `upscale_video` | |
| Wrong aspect photo for a reel | `outpaint_image` or `reframe` | Outpainting invents content at the edges: check it doesn't add rooms, views or features. Prefer `reframe.sh blur` when in doubt. |
| Agent cut-out for thumbnails / intro | `remove_background` | |
| Voiceover without recording | `list_voices` → `generate_audio` | Only with the agent's approved script. |

## Workflow
1. Upload the source with `media_upload` (follow the tool's instructions: upload, then `media_confirm`).
2. Generate with model `auto` unless the agent names a model.
3. Wait with `jobs_wait`, download the result, then finish locally: `grade.sh`, `join.py`, Remotion, captions, `export.sh`.

## Honesty rules
AI output must not misrepresent the property. Motion and upscaling are fine. Added or removed furniture, views, finishes or extensions count as virtual staging: only on explicit request, labelled as such, and checked against Expora's advertising rules before publishing.
