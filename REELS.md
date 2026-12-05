# REELS.md: making vertical short-form films (Reels, TikTok, Shorts)

This studio uses the Lemo-Opuscar library to make **vertical social reels**. `AGENTS.md`, `DIRECTOR.md` and `TECHNIQUE.md` still apply in full. This file adds the reel layer on top. **Where they conflict on format, length, pacing or delivery, this file wins**, unless the user asks for a landscape film.

## 0. When `reels-studio` is in the session (the creator's home studio)

If a `reels-studio` folder sits beside this one (`../reels-studio`), **it is in charge** and this library is only a source of extra looks:
- **Its `REELS-PLAYBOOK.md` wins** over this file on everything except the picture style: language (Malayalam first), tone, research, length, the map view, the SFX hook in the first second, the cover, and the "Reels made" table (never repeat a topic; add every new reel there, then commit and push `reels-studio`).
- **Voice = Gemini**, via `../reels-studio/00-setup/tools/tts_gemini.py`, then its `voice/trim.py` and `voice/align.py` (English) or the silence map (Malayalam). Kokoro (`core/tts/tts.py`) has no Malayalam: use it only for English and only if Gemini is unavailable.
- **SFX**: reuse `../reels-studio/00-setup/engine/public/sfx/*.wav` (thud + chime hook at 0.0 s, riser → kaching on the reveal) alongside this library's `sfx.py`.
- **Malayalam captions**: Noto Sans Malayalam, from `../reels-studio/00-setup/engine/node_modules/@fontsource/noto-sans-malayalam/` (copy the woff2 files into the film folder). Short on-screen labels stay in simple English.
- **The map view** is still required: draw it in the chosen style (e.g. a neon outline of Kerala, a watercolor map). `../reels-studio/00-setup/engine/src/videos/kerala-fares/kerala.json` has the Kerala outline.
- **Where the files go:** build in `films/<slug>/` here, then copy the final `<slug>.mp4` and `cover.jpg` to `../reels-studio/99-exports/` and keep a `../reels-studio/02-videos/<slug>/STATUS.md` noting "engine: lemo-opuscar, style: <name>".
- Everything below (frame, safe zones, recomposing for 9:16, captions, delivery checks) still applies.

## 1. Defaults (unless the user says otherwise)

| | Reel default | Why |
|---|---|---|
| Frame | **1080×1920 (9:16)**: pass `--size 1080x1920` to *every* page tool (`still`, `video`, `events`, `readcheck`) | Native on all three platforms |
| Frame rate | **30 fps**. If the style's `STYLE.md` sets 60 fps, keep 60. If it steps on twos (pixel, cel, stop-motion), render 30 and step the drawing to 12–15 fps | Platforms show 30/60; 24 can judder in feeds |
| Length | **20–35 s** target, 45 s max unless asked. Hard caps: Reels 3 min, Shorts 3 min, TikTok 10 min | Completion rate drives reach |
| Loudness | −14 LUFS, true peak ≤ −1 dBTP (what `mux.sh` already does) | Matches platform normalisation |
| Colour | `LEMO_COLOR=bt709` in front of `mux.sh` → yuv420p, bt709 | Avoids washed-out/over-dark colours after platform re-encode |
| Captions | **Burned in**, word-timed, always (most viewers start muted). Also deliver an `.srt` | |
| Language | The user's language; one language on screen (drop the demos' Chinese/English stack) | DIRECTOR.md §1 |

## 2. Recompose, never letterbox

Every `STYLE.md` and demo was designed for 16:9. Keep the style's invariants (look, palette, type, motion grammar, sound) and **re-lay out every shot for a tall frame**:
- Lay pages out from `innerWidth × innerHeight`, never hard-coded 1920×1080.
- Stack rather than spread: subject in the middle third, text above or below it, not beside it.
- Prefer vertical camera moves (tilts, rises, drops, top-down) and push-ins over wide pans.
- Type sizes go **up**: on-screen headline text 72–110 px, caption text 58–72 px, nothing that must be read under 44 px.
- A wide establishing shot becomes a tall detail shot, or a slow pan across a wider plate.
- Never put the 16:9 picture on blurred bars. That reads as a repost.

## 3. Safe zones (1080×1920)

Platform UI covers the edges. Anything that must be read goes **inside the safe box: x 80–940, y 250–1440**.

| Edge | Covered by | Keep clear |
|---|---|---|
| Top | status bar, "Reels / Following", search | 0–250 px |
| Bottom | username, caption, music line, progress bar | 1440–1920 px (≈480 px) |
| Right | like / comment / share / remix column | 940–1080 px (≈140 px) |
| Left | (little UI) | 0–80 px |

Burned-in captions sit in the **lower middle**, with their baseline around y 1300–1400. Never put them in the bottom 480 px. Check stills with the overlay:

```sh
.venv/bin/python reels/safezone.py films/<name>/stills/*.jpg      # writes *_safe.jpg beside each
```

## 4. Reel direction (on top of DIRECTOR.md)

- **The first 1.0 s is the hook.** Motion on frame 1 (no fade from black, no logo, no slow build). A visual question or a bold claim in big text by 0.5 s, and the narrator starts speaking by 0.3 s.
- **Hook formulas that work:** a surprising number ("This farm grows 4,000 cups a day"), a contradiction ("Everyone waters cactuses wrong"), a payoff preview (show the end state first, then "here's how"), a direct "you" address.
- **Change something every 1.5–3 s:** a cut, a camera move, new text or a new element. Never hold one static picture over 3 s.
- **Story shape for 20–35 s:** Hook (0–2 s) → Setup (2–8 s) → 2–4 beats that escalate (8–28 s) → Payoff (last 3–5 s) → loop point.
- **Loop it.** Make the last frame match or flow into the first frame, so a replay feels seamless. Loops count as extra views.
- **One idea per reel.** If the treatment needs "and also", that is a second reel.
- **CTA is optional and small:** last 1.5 s, one line ("Follow for part 2"), inside the safe box. No end card longer than 2 s.
- **Narration is faster:** Kokoro `speed` 1.0–1.1 (the library's default 0.92 is for cinematic films). About 2.6–3 words per second.
- **Music lands on the cut.** Put the first strong downbeat on the hook text, and line cuts up with beats (`events.mjs` cues).

## 5. Captions

- 1–4 words per chunk, timed from `words.json` (written by `asr_check.py`). Highlight the word being spoken (style's accent colour).
- Use the style's own type where it is readable at phone size; otherwise a heavy sans with a 6–10 px outline or a soft shadow plate.
- Put every caption in `window.TEXTS(t)` (with `pass: true`, since the narration covers reading time) and run `readcheck` for the other on-screen text with `--size 1080x1920`.
- Also write `<name>.srt` with `core/render/srt.py` for platforms that take caption files (YouTube).

## 6. Choosing a style for a reel

Ask what the reel is **for**, then suggest 2–3 styles:

| Reel type | Strong styles |
|---|---|
| Explainer / "how it works" | Whiteboard Explainer, Stick-figure Explainer, Tablet Sketch Explainer, Exploded Teardown, Isometric Infographic, Scale Zoom Explainer |
| Product / launch | Glass Product Render, Dark Tech Keynote, Tabletop App Flythrough, Exploded Teardown, Sci-fi Hologram HUD |
| News / facts / data | Caption News, Broadcast News Package, Data Storytelling, Satellite Briefing, Live Countdown Split-screen |
| Story / brand / small business | Watercolor Brush, Crayon Picture Book, Paper Pop-up Book, Neon Tubes, Silkscreen Travel Poster, Memphis Diorama |
| Music / mood / hype | Text Flash Cuts ✦, Silhouette Rhythm, Neon Tubes, Constructivist Montage, Scratch Film, Double Exposure |
| Funny / meme-y | Microgame Frenzy, Rhythm Game Show, 1930s Rubber Hose Cartoon, Sci-Fi Sitcom Toon, 1920s Silent Film |
| History / culture | Ukiyo-e, Chinese Ink Wash, Shadow Puppetry, Vintage Engraving Collage, 1920s Newsreel |

Every style's demo: https://lemomo-ai.github.io/lemo-opuscar/

**Render cost in this environment:** there is no GPU here, so WebGL runs on software. 3D/shader-heavy styles (Low-poly Island, 3D Map Explainer, Satellite Briefing, LiDAR Survey, Glass Product Render, Crayon World 3D, Memphis Diorama, Paper Pop-up Book, 2.5D Pixel Art, Stained Glass) render much more slowly. Mention it when suggesting them, and render with `--workers` up to the core count.

## 7. Brief: the reel additions

Add these to the one round of questions (AGENTS.md Workflow §1), skipping what's already answered:
- **Platform(s)**: Reels / TikTok / Shorts / all (default: all, same file).
- **Length**: default 30 s.
- **The one-sentence point** of the reel and the **hook line**, if they have one (otherwise you write 3 options in the treatment).
- **CTA**, if any (follow, link in bio, comment a word).
- **Brand kit**: handle, logo, colours, font.

## 8. Treatment: the reel additions

`TREATMENT.md` adds three sections:
1. **Hook**: 3 candidate first-2-second openings, the choice and why.
2. **Beat sheet** with timestamps at the 1.5–3 s change rhythm (§4).
3. **Loop**: how the last frame returns to the first.

## 9. Build and deliver

```sh
# render (from the library root)
node core/render/still.mjs films/<name> 0.5 5 15 --size 1080x1920
node core/render/video.mjs films/<name> --fps 30 --size 1080x1920 --workers 4 --out films/<name>/out/video.mp4
LEMO_COLOR=bt709 sh core/render/mux.sh films/<name>/out/video.mp4 films/<name>/mix.wav films/<name>/<name>.mp4 30 1
sh reels/finish.sh films/<name> <name> <cover-second>
```

`reels/finish.sh` checks the master (9:16, H.264, yuv420p, AAC, length, loudness), writes `cover.jpg` (1080×1920) and its safe-zone preview, and a 4:5 grid crop preview `cover_grid.jpg`. Put the cover's title inside the centre 1080×1350 so the profile grid crop keeps it.

Deliver in the project folder:
- `<name>.mp4`: 1080×1920, 30 fps (or the style's rate), H.264 + AAC, −14 LUFS
- `<name>.srt`
- `cover.jpg`, `cover_grid.jpg`
- `POST.md`: a caption for each platform (hook line first, 1–3 short lines, 3–5 relevant hashtags) plus the alt text
- Everything DIRECTOR.md §11 asks for

## 10. Keep your work

This cloud container is temporary. Finished films in `films/` are ignored by git and **vanish with the session**. Download the `.mp4` files, or ask Claude to push the project to your own GitHub repo.
