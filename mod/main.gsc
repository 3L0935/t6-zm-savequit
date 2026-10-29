// T6 Save & Quit — mod entry point.
//
// This file exists so the build has a real source to package, and so the
// merge guard's mandatory build has something valid to compile.
//
// The save/load logic is NOT written yet on purpose: it depends on the
// persistence primitive, which is still being settled (see
// notes/STATUS.md and research/engine-notes.md). Filling this file with a
// half-designed serializer would lock in a format before we know how it is
// stored.
//
// Constraints that apply to everything added here later:
//   - the target is the Android port: compiled bytecode only, and no
//     PrintLine in shipped code (it is reported to crash the port);
//   - one save per map, written at the inter-round boundary;
//   - a game over destroys the save, a voluntary quit keeps it.

main()
{
}

init()
{
}
