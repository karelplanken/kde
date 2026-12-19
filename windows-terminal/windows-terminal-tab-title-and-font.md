<a href="../README.md">Back to README</a>

# Windows Terminal: tab title and font for Oh My Posh

The oh-my-posh theme (`custom.atomic.omp.json`) is shared between PowerShell
and bash (WSL), but some Windows Terminal settings are per machine and must
be set by hand on every new machine.

## 1. Use a Nerd Font **Mono** variant

**Symptom:** in the path segment, the arrow glyph (`\uea9c`) between the
folder icon and the directory name overlaps the directory name.

**Cause:** non-Mono Nerd Fonts draw icon glyphs about 1.5–2 cells wide, while
the terminal reserves only one cell. The zero-width spaces (`\u200b`) in the
template add no extra room.

**Fix:** set the font to a Mono variant, e.g. **Hack Nerd Font Mono**,
under Settings → Defaults → Appearance → Font face, or in `settings.json`:

```json
"profiles": {
    "defaults": {
        "font": { "face": "Hack Nerd Font Mono" }
    }
}
```

## 2. Allow title changes in the Ubuntu (WSL) profile

**Symptom:** the tab shows `user@hostname` (from `console_title_template`)
in PowerShell, but stays `Ubuntu` in bash.

**Cause:** the Ubuntu profile suppressed application title changes, although
`suppressApplicationTitle` did not appear in its `settings.json` entry. The
value most likely comes from a profile fragment or dynamic-profile default
(see `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\`), which can
differ per machine.

**Fix:** set it explicitly on the Ubuntu profile entry in `settings.json`,
then restart Windows Terminal:

```json
{
    "name": "Ubuntu",
    "suppressApplicationTitle": false
}
```

**Quick test** (in bash):

```bash
printf '\e]0;test\a'; sleep 5
```

If the tab doesn't show `test`, title changes are being suppressed.
