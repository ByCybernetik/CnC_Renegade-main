# WWUI porting notes (MinGW / Wine)

## Configuration dialog page fault

**Symptom:** Crash when opening main menu → Options → Configuration (`TechOptionsMenuClass`), with `page fault on read access to 0x00000000` in `DlgConfigPerformanceTabClass::Build_Expert_Window_List` (`mov (%eax), %edx` after `Get_Dlg_Item(IDC_EXPERT_CHECK)`).

**Cause:** `DialogParserClass::Parse_Template` only mapped custom control class strings (`msctls_trackbar32`, `SysTabControl32`, …). Standard `.rc` lines such as:

```rc
CONTROL "IDS_MENU_TEXT713",IDC_EXPERT_CHECK,"Button", BS_AUTOCHECKBOX | WS_TABSTOP, ...
```

leave `ctrl_type == 0`, so `DialogBaseClass` never instantiates `CheckBoxCtrlClass` and `Get_Dlg_Item` returns `NULL`.

**Fix (2025):** In `dialogparser.cpp`, map string class names to `CONTROL_TYPE`: `Button`, `Static`, `Edit`, `ComboBox`, `ListBox`, `ScrollBar`. `dlgconfigperformancetab.cpp` also guards a missing expert checkbox instead of dereferencing null.

**Verify:** Open Configuration; Performance tab shows expert checkbox and detail sliders; no crash on Audio/Video tabs.

## Level loading screen progress bar frozen

**Symptom:** Mission load backdrop appears (text, hints) but the green bar at the bottom of the W3D backdrop does not move.

**Status:** Fixed and verified on Wine/MinGW (2025).

### How it works (vanilla design)

The bar is **not** a Win32 control. It is a frame in a W3D hierarchy animation baked into the load backdrop mesh:

| Piece | Role |
|-------|------|
| `campaign.ini` `[BackdropN]` | `Model IF_LVLxxLOAD` selects backdrop + W3D file |
| `if_lvlXXload.w3d` on disk | HLOD + anim `IF_LVLXXLOAD.IF_LVLXXLOAD` (~61 frames @ 30 FPS) |
| `LoadingScreenClass` (`combatgmode.cpp`) | Parses backdrop lines, drives UI text and progress |
| `MenuBackDropClass` (`menubackdrop.cpp`) | Loads model, binds anim, scrubs frame vs. percent |
| `Set_Animation_Percentage(p)` | `frame = (num_frames - 1) * clamp(p, 0, 1)` in `ANIM_MODE_MANUAL` |

Mission → backdrop mapping: `CampaignManager::Select_Backdrop_Number()` uses `cGameData::Get_Mission_Number_From_Map_Name()` (e.g. `M13.mix` → backdrop **13** → `[Backdrop13]` in `campaign.ini`).

Animation name is always `"%s.%s"` of the model name (e.g. `IF_LVL00LOAD.IF_LVL00LOAD`), matching the name inside the W3D chunk.

### Failure modes on Linux / Wine / case-sensitive data

1. **Render not pumped** — progress math runs but the user sees one frozen frame until `Pump_Loading_Screen()` is called during long synchronous load steps.
2. **`.w3d` path / case** — game data may ship as `if_lvl01load.w3d` while code requests `IF_LVL01LOAD.w3d`.
3. **Wrong or missing `HAnim`** — `Anim == NULL` or `Get_Num_Frames() < 2`; scrubbing is a no-op.
4. **Stale animation name** — `Set_Model()` used to call `Play_Animation()` before `Set_Animation()`, so the loading backdrop could still resolve the **menu** anim (`IF_BACK01.IF_BACK01`, 19 chars) even after the load model preloaded correctly (61 frames in the asset manager).
5. **`Get_HAnim` on-demand path** — must derive the W3D filename from the substring **before the first dot** in the anim name (`IF_LVL01LOAD.w3d`), not from `animname+1` (that produced bogus names like `IF_LVL01LOAD.IF_LVL01LOAD.w3d`).
6. **Nested `Load_3D_Assets` during anim load** — `HRawAnimClass::Load_W3D` must use `Peek_HTree()` before `Get_HTree()` so parsing one file does not re-enter asset load mid-chunk.

### Fixes (by file)

**`Commando/combatgmode.cpp`**

- `Pump_Loading_Screen()` — call `LoadingScreenClass::Render()` + `Windows_Message_Handler()` during sync load (`Release_Level`, `Pre_Load_Level`, `SystemSettings::Apply_All`, thread start, etc.).
- `Set_Animation_Percentage()` before `backdrop.Render()` each frame.
- If `TimeManager::Get_Frame_Seconds()` is 0, use `Get_Frame_Real_Seconds()` for load UI smoothing.
- **Order:** `Set_Animation(anim_name)` then `Set_Model(desc)` (not the reverse). Ensures `AnimationName` is `IF_LVLxxLOAD.IF_LVLxxLOAD` before the model is created and anim is applied.

**`wwui/menubackdrop.cpp`**

- `AnimationName = ""` in constructor.
- `backdrop_preload_model_w3d()` + `backdrop_try_load_w3d_file()` — load backdrop `.w3d` with lowercase retry and `../` paths (load-screen only; not global `Load_3D_Assets`).
- `backdrop_resolve_hanim()` — `Get_HAnim`, canonical `basename.basename` fallback, iterator match score ≥ 80 (exact or prefix), require ≥ 2 frames.
- `Set_Model()` — preload + `Create_Render_Obj`; call `Play_Animation()` only if `AnimationName` is already set.
- `Play_Animation()` — resolve even without model; apply to model when both exist; fallback `Model->Get_Name()` → `name.name`.

**`ww3d2/assetmgr.cpp`**

- `assetmgr_try_load_w3d_file()` — lowercase retry for on-demand loads in `Create_Render_Obj` and `Get_HAnim` only.
- `Get_HAnim()` — W3D basename = characters before first `.` in anim name; `Unregister_Missing()` on success.
- `Peek_HAnim()` / `Peek_HTree()` / `Is_HAnim_Missing()` — query without loading or marking missing.

**`ww3d2/hrawanim.cpp`**

- `Peek_HTree(HierarchyName)` during `Load_W3D` to avoid re-entrant `Get_HTree` → `Load_3D_Assets` while the same file is still being parsed.

### What not to do

Do **not** re-enable global “accept duplicate hierarchy / animation as success” in `htreemgr.cpp` / `hanimmgr.cpp` or block all nested `Get_HTree` in `Load_3D_Assets` without scoping. Those changes made the load screen work in isolation but **broke first-person weapon meshes** (`weaponview.cpp` uses `Get_HAnim` on shared asset state).

Scoped fixes (backdrop preload, on-demand lowercase, resolve fallbacks) are safe; global duplicate tolerance is not.

### Game data checklist

Example layout under the game root (e.g. `Other/ren/`):

```
campaign.ini     → [Backdrop13] 0=Model IF_LVL00LOAD
if_lvl00load.w3d → anim IF_LVL00LOAD.IF_LVL00LOAD, 61 frames, HLOD IF_LVL00LOAD
```

M01 uses `[Backdrop1]` / `IF_LVL01LOAD` / `if_lvl01load.w3d` the same way.

### Verify

1. Build: `ninja -C Code/build-mingw Commando/lib/renegade.exe`
2. Run from game data dir; load campaign mission (M13 or M01).
3. Loading screen: bar anim advances with percent; text still correct.
4. In mission: first-person weapon model/anim still renders.

Related: menu music / FAudio — `WWAudio/mingw/README-wwaudio.md`; configuration crash — section above in this file.
