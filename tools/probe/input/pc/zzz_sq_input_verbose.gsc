// PC-only trace mirror for zzz_sq_input.gsc.
//
// logprint() produced no sink in the first PC run (nothing in console.log,
// console_zm.log or main/games_mp.log), so the probe mirrors every trace line
// through println() when this flag is set. main() runs before the probe's
// init(), so the flag exists before the first trace line.
//
// Do NOT deploy this file on the Android port: println() is the reported crash
// candidate there (research/t6requiem-port.md section 3). On the port the probe's
// own logprint() route is the one that works (games_mp.log).
main()
{
    level.sq_input_verbose = 1;
}

init()
{
}
