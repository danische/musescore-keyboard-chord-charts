# MuseScore Keyboard Chord Charts

This MuseScore 4 plugin adds a miniature keyboard and chord name to the score.
Install the [Keyboard Chord Diagram font](https://www.fontspace.com/keyboard-chord-diagram-font-f25876)
and keep the QML file, both runtime JavaScript files and logo together in the plugin folder.

![chords](images/chords.png)

## Using the plugin

Select a range or leave the score unselected for the whole score. Run
KeyboardChordCharts, choose a mode and click **Add charts**.

- **Chords** shows notes played together at each position.
- **Arpeggios** combines notes in each bar, separately for each staff and voice.
  The diagram appears at the first visible note. Repeated pitches appear once.
  If the harmony changes mid-bar, select just one arpeggio at a time.
- **Smart** gives each set of two or more simultaneous visible pitches its
  own diagram. It groups single notes until the next chord or bar line,
  separately for each staff and voice. Select the entire score or leave it
  unselected for the same Smart behavior.

Without a selection, Chords and Arpeggios skip groups with fewer than three distinct visible pitches.
A range selection includes smaller groups too. A question mark means the
chord name was unrecognized. The diagram still shows the keys.

## Run tests

Run `npx jest` from the project root.
