const { collectNotes, getChordChart } = require('./keyboardChordCharts');

function visible(...pitches) {
    return pitches.map(pitch => ({ pitch, visible: true }));
}

test('chord mode keeps successive attacks separate', () => {
    const groups = [];
    collectNotes(groups, visible(60, 64, 67), 0, 0, "Chords");
    collectNotes(groups, visible(60, 65, 69), 480, 0, "Chords");
    expect(groups.map(g => g.notes)).toEqual([[60, 64, 67], [60, 65, 69]]);
});

test('arpeggios anchor at the first visible attack and stop at bar lines', () => {
    const groups = [];
    collectNotes(groups, [{ pitch: 72, visible: false }], 0, 0, "Arpeggios");
    collectNotes(groups, visible(67), 480, 0, "Arpeggios");
    collectNotes(groups, visible(64), 960, 0, "Arpeggios");
    collectNotes(groups, visible(60, 67), 1440, 0, "Arpeggios");
    collectNotes(groups, visible(60, 72), 1920, 1920, "Arpeggios");
    expect(groups).toEqual([
        { groupTick: 0, tick: 480, notes: [60, 64, 67] },
        { groupTick: 1920, tick: 1920, notes: [60, 72] }
    ]);
    expect(getChordChart(groups[0].notes)).toBe(getChordChart([60, 64, 67]));
});

test('Smart separates chords and runs of single notes within and across bars', () => {
    const groups = [];
    const attacks = [[60, 64, 67], [67], [64], [60], [62, 65], [65, 69, 72], [69], [65], [60]];
    attacks.forEach((notes, i) => {
        collectNotes(groups, visible(...notes), i * 240, i < 8 ? 0 : 1920, 'Smart');
    });
    expect(groups.map(g => [g.tick, g.notes])).toEqual([
        [0, [60, 64, 67]], [240, [60, 64, 67]], [960, [62, 65]],
        [1200, [65, 69, 72]], [1440, [65, 69]], [1920, [60]]
    ]);
});

test('Smart ignores hidden notes when identifying a single-note run', () => {
    const groups = [];
    collectNotes(groups, [...visible(67), { pitch: 72, visible: false }], 480, 0, 'Smart');
    collectNotes(groups, visible(64), 960, 0, 'Smart');
    expect(groups).toEqual([{ groupTick: 0, tick: 480, notes: [64, 67] }]);
});
