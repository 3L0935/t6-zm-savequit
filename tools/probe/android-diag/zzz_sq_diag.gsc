// Probe only: sample integration state without changing the round callback.
main() {}

init()
{
    level thread sq_diag_sample();
}

sq_diag_sample()
{
    level endon( "end_game" );
    setdvar( "sq_diag_probe", "sampling" );
    for (i = 0; i < 1800; i++)
    {
        if (isdefined( level.sq_runtime ))
        {
            rt = level.sq_runtime;
            setdvar( "sq_diag_time", gettime() );
            setdvar( "sq_diag_intent", rt.intent );
            setdvar( "sq_diag_entered", rt.entered );
            setdvar( "sq_diag_restored", rt.restored );
            setdvar( "sq_diag_disabled", rt.disabled );
            setdvar( "sq_diag_round", level.round_number );
            if (isdefined( rt.provider )) setdvar( "sq_diag_open", rt.provider.open );
            if (isdefined( level.sq_error )) setdvar( "sq_diag_error", level.sq_error );
            if (isdefined( rt.trace ))
            {
                for (j = 0; j < rt.trace.size; j++)
                    setdvar( "sq_diag_trace" + j, rt.trace[j] );
                setdvar( "sq_diag_count", rt.trace.size );
            }
        }
        wait 0.05;
    }
    setdvar( "sq_diag_probe", "finished" );
}
