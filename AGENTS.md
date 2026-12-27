# Keyboard Chord Charts

This MuseScore 4 plugin helps the player recognize a chord faster than reading
the individual notes. It puts a miniature keyboard at the chord's position,
usually above the staff. Preserve the actual keys and their spacing across
octaves and inversions. The chord name is a secondary cue. Even when the name
is unknown, the keyboard should still show what to play.

## How it works

- `keyboardChordCharts.qml` is the plugin entry point. MuseScore loads it
  directly with the two adjacent JavaScript files and `logo.png`. There is
  no build step. The `MuseScore 3.0` import is the API version used here.
- `addCharts` scans each staff and all four voices independently. Without a
  selection Chords and Arpeggios process groups with at least three visible pitches across
  the score. In a range selection it also processes single notes and dyads.
  The dialog defaults to Chords (one group per attack). Arpeggios groups
  visible pitches by measure within each voice and staff, anchored to the
  first included attack. Smart gives each attack with two or more distinct
  visible pitches its own diagram and groups single notes until the next
  chord or bar line. Smart includes small groups even without a selection.
  Repeated pitches count once. Octaves stay distinct.
- The plugin adds two staff text elements per group, one for the name and
  one for the diagram. It places diagrams below the staff for zero-based
  voice indices 1 and 3. Keep edits grouped in one undo command. Running
  again adds another set of annotations.
- Both helpers expect nonempty, ascending MIDI pitches. `collectNotes`
  filters hidden notes, sorts pitches and removes duplicates. Watch for empty
  lists in selections where every note is hidden.
- `keyboardChordCharts.js` encodes a keyboard as text. Lowercase `w` and `b`
  mean unplayed white and black keys. Uppercase `W` and `B` mark played keys.
  Preserve separators and bold markup. Despite its name,
  `getStartPositionOnCorG` starts at C or F at or below the lowest pitch.
  The diagram ends on a white key. The current table covers pitches 0–107.
- QML applies Jochen Pietsch's [Keyboard Chord Diagram font](https://www.fontspace.com/keyboard-chord-diagram-font-f25876).
  Install it separately for visual checks. Literal letters in the score
  are a reason to check font availability and the QML font tag.
- `chordNames.js` matches exact intervals from the bass, starting at 1 and
  adding 0.5 per semitone. It recognizes selected triads, inversions and
  seventh chords, uses the key signature for spelling and returns `?` for
  unmatched patterns. Keep the QML functions and Jest's CommonJS exports
  usable when changing this file.

## Checking changes

Run `npx jest` from the repository root with Node.js and
npm available. Jest is not pinned in `package.json`. Extend these tests for
changes to recognition or spelling. The grouping tests cover all three modes. Check layout in MuseScore.

For rendering or traversal changes, open a copy of `examples/chords.mscz`
in MuseScore 4 and compare with `images/chords.png`. The example already
contains diagrams. Check a selected range and a full-score run separately,
undoing between runs. Verify highlighted keys, black-key boundaries, voice
placement and readability at normal score zoom.
