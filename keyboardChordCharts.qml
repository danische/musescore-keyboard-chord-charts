//=============================================================================
//  MuseScore
//  Music Composition & Notation
//
//  Keyboard Chord Charts Plugin
//
//  Copyright (C) 2023 Daniel Marty

//  Based on the work https://musescore.org/en/project/piano-keyboard-diagram
//  and on the Font from Jochen Pietsch https://www.fontspace.com/keyboard-chord-diagram-font-f25876

//  This program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License version 2
//  as published by the Free Software Foundation and appearing in
//  the file LICENCE.GPL
//=============================================================================

import QtQuick 2.2
import Muse.UiComponents as MU
import MuseScore 3.0
import "keyboardChordCharts.js" as KeyboardChordCharts
import "chordNames.js" as ChordNames

MuseScore {
   version: "1.0"
   title: "KeyboardChordCharts"
   thumbnailName: "logo.png"
   categoryCode: "diagrams"
   // MuseScore scans for dialog metadata before the first code block.
   pluginType: "dialog"
   id: dialog
   property string mode: "Chords"
   width: 400
   height: 210
   onRun: console.info("[KeyboardChordCharts] Dialog started")

   Column {
      anchors.centerIn: parent
      width: parent.width - 40
      spacing: 8

      MU.RoundedRadioButton {
         width: parent.width
         text: qsTr("Chords — notes played together")
         checked: dialog.mode === "Chords"
         onToggled: dialog.mode = "Chords"
      }
      MU.RoundedRadioButton {
         width: parent.width
         checked: dialog.mode === "Arpeggios"
         onToggled: dialog.mode = "Arpeggios"
         text: qsTr("Arpeggios — one chart per bar per voice")
      }
      MU.RoundedRadioButton {
         width: parent.width
         checked: dialog.mode === "Smart"
         onToggled: dialog.mode = "Smart"
         text: qsTr("Smart — chords and arpeggios in each bar")
      }
      Row {
         anchors.right: parent.right
         spacing: 8
         MU.FlatButton {
            text: qsTr("Cancel")
            onClicked: quit()
         }
         MU.FlatButton {
            text: qsTr("Add charts")
            accentButton: true
            onClicked: {
               curScore.startCmd()
               try {
                  let count = addCharts(dialog.mode)
                  console.info("[KeyboardChordCharts]", dialog.mode,
                               "charts added", count)
               } finally {
                  curScore.endCmd()
                  quit()
               }
            }
         }
      }
   }

   function addChart(cursor, notes) {
      let name = newElement(Element.STAFF_TEXT);
      name.text = ChordNames.getChordName(notes, cursor.keySignature);
      cursor.add(name);

      let chart = newElement(Element.STAFF_TEXT);
      chart.fontSize *= 1.75;
      chart.text = '<font face="Keyboard Chord Diagram"/><font size="21"/>' +
                   KeyboardChordCharts.getChordChart(notes);
      if (cursor.voice === 1 || cursor.voice === 3)
         chart.placement = Placement.BELOW;
      cursor.add(chart);
   }

   function addCharts(chartMode) {
      let count = 0;
      var cursor = curScore.newCursor();
      var startStaff;
      var endStaff;
      var endTick;
      var fullScore = false;
      cursor.rewind(1);
      if (!cursor.segment) { // no selection
         fullScore = true;
         startStaff = 0; // start with 1st staff
         endStaff = curScore.nstaves - 1; // and end with last
      } else {
         startStaff = cursor.staffIdx;
         cursor.rewind(2);
         if (cursor.tick === 0) {
            // this happens when the selection includes
            // the last measure of the score.
            // rewind(2) goes behind the last segment (where
            // there's none) and sets tick=0
            endTick = curScore.lastSegment.tick + 1;
         } else {
            endTick = cursor.tick;
         }
         endStaff = cursor.staffIdx;
      }

      for (var staff = startStaff; staff <= endStaff; staff++) {
         for (var voice = 0; voice < 4; voice++) {
            cursor.rewind(fullScore ? 0 : 1);
            cursor.staffIdx = staff;
            cursor.voice = voice;

            let groups = [];
            while (cursor.segment && (fullScore || cursor.tick < endTick)) {
               if (cursor.element && cursor.element.type === Element.CHORD) {
                  KeyboardChordCharts.collectNotes(groups, cursor.element.notes,
                     cursor.tick, cursor.measure.firstSegment.tick, chartMode);
               }
               cursor.next();
            }

            for (let i = 0; i < groups.length; i++) {
               let group = groups[i];
               if (fullScore && chartMode !== "Smart" && group.notes.length < 3)
                  continue;
               cursor.rewindToTick(group.tick);
               addChart(cursor, group.notes);
               count++;
            }
         }
      }
      return count;
   }
}
