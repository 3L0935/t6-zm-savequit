// T6 Save & Quit — mod entry point.
//
// This file exists so the build has a real source to package, and so the
// merge guard's mandatory build has something valid to compile.
//
// The format contract is declared in _savequit_schema.gsc and exercised by
// tools/test_roundtrip. The storage library is available to explicit callers;
// runtime capture and restore hooks are not installed. See README.md and
// research/storage-core-gsc.md.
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
