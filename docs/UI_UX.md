# UI and controls

## Milestone E · Approved baseline

The initial focus is Continue for a valid campaign, New game otherwise. Esc closes the current paper or panel before pausing. F1 opens Comfort when player control is available. Use arrows, Enter or mouse. Left and right adjust values. The four movement directions accept unique physical letters except E, F and J. Rebinding is cancelable with Esc. Settings persist immediately. Confirmations default to Cancel. The final Journal uses a tighter document grid. See [playtest and limits](RELEASE_CANDIDATE.md).

## Milestone D · Comfort and failure

F1 pauses the candidate during play. Reduced flashing, quieter scares, reduced camera motion, dialogue subtitles and game gain save on close to `user://northline_comfort.cfg`. Esc resumes. Reduced flashing applies to director effects. Existing crash lamps can still pulse. The objective and short cues introduce Shift, Ctrl and E. Retry from checkpoint gets first focus after capture. Restart shift reloads the active scene. Keyboard and mouse share native focus and activation. [Review](HIDING_AND_SURVIVAL.md).

## Milestone C · Comfort in the review scene

Select **Encounters** in the F6 scene and open **Comfort** in the Inspector before playing. **Reduced Flashing** suppresses the lamp dip and limits receiver distortion. **Quiet Stings** attenuates the recognition transient by 10 dB. These are local review-scene settings. Existing camera, subtitle, audio bus and input settings are preserved.

The receiver fragment uses the existing caption panel. Reading, code entry, the journal and loss of gameplay focus cancel an apparition. The forecourt and stockroom objectives still describe where to go. A sighting is never a required action. [Review](HORROR_ENCOUNTER_DIRECTOR.md).

## Milestone B · Approved F5

The receiver has timed subtitles including sound cues. Space or Enter hangs up. Tab and J track the current lead. E opens a compartment, a second E examines it and closing the record returns the panel. The key gets pickup feedback and its own Items entry. The existing journal supports three items, sixteen documents and the visited task history. Reopen Dashcam audio for playback and transcript. Closing it stops audio and returns focus.

Verified 52 checks per size at 960 × 540, 1280 × 720 and 1920 × 1080. [Captures](../reviews/northline_progression/README.md).

The prototype opens directly into first person with the cursor captured. A small center dot becomes brighter over a valid target. The contextual prompt appears near the lower center.

| Input | Expected response |
| --- | --- |
| W / A / S / D | Walk forward, left, backward or right relative to body facing |
| Hold Shift while moving | Sprint until released |
| Mouse | Turn and look up or down |
| E | Activate the targeted object once per press |
| F | Toggle the flashlight once per press |
| Esc or loss of application focus | Release the cursor, stop looking and ease to a halt |
| Left-click in the game | Capture the cursor and resume control |

Releasing the cursor leaves physics running. Walking and sprinting have distinct step rhythms, strafing adds a slight lean, and sprinting widens the FOV. The view settles when movement stops. The player Inspector lets the creator disable camera motion and sprint FOV independently. See the [tuning defaults](ARCHITECTURE.md).

## Maintenance · Task 012

The dark steel dial uses Bebas Neue numerals, a bright rim on the active wheel and Source Sans 3 actions. Left/Right or Tab selects, Up/Down turns and typing digits advances. Click the upper or lower half or scroll. Enter, Space or Unlock submits. H or Hint advances three hints. Errors retain the digits for retry. Esc or Back closes and restores the previous gameplay gates. The lock retains its settings until restart.

The printed maintenance note uses the existing memo template. Only the personal letter uses Caveat handwriting. The journal fits both items, six papers and six clues. Opening the vent alone leaves the letter unread. [Rendered review](../reviews/task012/README.md).

## Field Journal · Task 011

- **J** opens or closes the journal during exploration. Click a section or use arrows or Tab and Enter. Paper-colored selection, a narrow rust focus mark and a lighter hover distinguish current page, keyboard focus and pointer. **Esc** backs out one level. **E** also closes paper. Review returns to the document button. Closing the journal recalls the current objective.
- A translucent charcoal wash leaves the station visible. The station mark, chapter, worn paper tab, two rules and 70 px Bebas Neue title frame one column of choices and one reading area. Source Sans 3 carries body copy. The item page pairs a still render with category, name and description. Section changes fade over 140 ms.
- Movement, look, flashlight and the targeting ray are gated while browsing. The world continues. Journal access waits during the register delay, caller dialogue, pre-blackout silence, cabinet opening, restoration and footsteps. A ringing phone keeps ringing. On focus loss, refocus and left-click to recapture if the pointer remains free.
- Pickup uses the same unboxed notice as objectives for a three-second hold. **Tab** can replace it immediately. [Captured views](../reviews/task011/README.md).

## NORTHLINE After Hours · Task 010.2

- **Tab** brings back the current objective. Recall adds the chapter above the objective title. New objectives may include a short completion line. The plain Tab reminder sits below the directions. Text fades in over 0.22 s, holds for eight seconds and fades out over 0.55 s without moving.
- **E** opens the checklist or a delivery slip. **E** or **Esc** closes it. Gameplay input and the reticle are suspended while reading. Closing restores the prior HUD, interaction gate and focused mouse mode. Slips retain June’s clues. Check marks follow progress automatically.
- **E** appears only with an available action. Locked, blocked and moving doors show status. An unpowered switch says “No power”. The 4 px dot, Inspector settings and 150 ms prompt fade remain. Prompts sit at 74% height and the caller caption at 89.5%.

### Shared visual roles

[Theme](../scenes/ui/gameplay_theme.tres) sizes use a 1280 × 720 canvas. Bebas Neue Regular carries the 36 px objective title and 19 px chapter. Barlow Condensed Bold stays on 35 px document headings. Source Sans 3 Regular carries 21 px instructions. Semibold carries 22 px actions, 25 px dialogue and tracked 14 px labels. See the [screen review](../reviews/task010_2/README.md).

Keep objectives and centered telephone captions text-only. Use a fine outline and shadow on the glyphs for contrast. Reserve panels and keycaps for other surfaces.

Use midnight `#101414` for backing, graphite `#252B2C` for ink, aged ivory `#E8E4D9` for text, muted steel `#9BA5A0` for hardware and restrained red `#AD4239` for attention marks. Keep text above paper wear. Pair color with words or a mark. Reuse the Keycap, Strip and paper styles for future screens. No persistent task list or menu.
