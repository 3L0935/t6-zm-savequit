// T6 Save & Quit — mod entry point.
//
// Runs on every map. It installs nothing unless the map-start intent asked to
// resume, so a fresh run keeps the stock driver untouched.
//
// Constraints that apply to everything here:
//   - the target is the Android port: compiled bytecode only, and no PrintLine
//     in shipped code (it is reported to crash the port);
//   - one save per map, written at the inter-round boundary;
//   - a game over destroys the save, a voluntary quit keeps it.
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_capture;
#include scripts\zm\_savequit_resume;

main()
{
}

init()
{
    map = getdvar("mapname");
    if (!isdefined(map) || !scripts\zm\_savequit_store::map_valid(map)) return;

    // Debris identity must be captured while every trigger still exists: an
    // opened debris deletes its own trigger, so the set is only recoverable from
    // this init snapshot.
    scripts\zm\_savequit_capture::snapshot_debris();

    if (getdvar("sq_intent") != "resume") return;
    if (!isdefined(scripts\zm\_savequit_store::read(map))) return;
    scripts\zm\_savequit_resume::install("resume");
}
