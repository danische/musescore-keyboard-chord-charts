const { collectNotes, getChordChart } = require('./keyboardChordCharts');

function visible(...pitches) {
    return pitches.map(pitch => ({ pitch, visible: true }));
}

test('chord mode keeps successive attacks separate', () => {
    const groups = [];
    collectNotes(groups, visible(60, 64, 67), 0, 0);
    collectNotes(groups, visible(60, 65, 69), 480, 480);
    expect(groups.map(g => g.notes)).toEqual([[60, 64, 67], [60, 65, 69]]);
});

test('arpeggios anchor at the first visible attack and stop at bar lines', () => {
    const groups = [];
    collectNotes(groups, [{ pitch: 72, visible: false }], 0, 0);
    collectNotes(groups, visible(67), 480, 0);
    collectNotes(groups, visible(64), 960, 0);
    collectNotes(groups, visible(60, 67), 1440, 0);
    collectNotes(groups, visible(60, 72), 1920, 1920);
    expect(groups).toEqual([
        { groupTick: 0, tick: 480, notes: [60, 64, 67] },
        { groupTick: 1920, tick: 1920, notes: [60, 72] }
    ]);
    expect(getChordChart(groups[0].notes)).toBe(getChordChart([60, 64, 67]));
});
