// Edge state machine for the E3 input probe. Pure: no engine call, no thread.
//
// Included by zzz_sq_input.gsc (deployed next to it under scripts/zm/ on PC;
// gsc-tool inlines the include into the compiled bytecode for the port) and
// executed directly by tools/test_input_probe through tools/lib/gsc_offline.js.
//
// st layout: [0]=prev (-1 until the first sample), [1]=current run length,
// [2]=down count, [3]=up count, [4]=longest run, [5]=total true samples,
// [6]=run length captured at the last release, [7]=event of this sample.
//
// T6 copies arrays on assignment, so a caller must store the returned state
// back (level.sq_edge[slot] = sq_edges_step(level.sq_edge[slot], value)).
// The first sample only reports the initial state: a button already held when
// the panel opens is never counted as a press.

sq_edges_init()
{
    st = [];
    st[0] = -1;
    st[1] = 0;
    st[2] = 0;
    st[3] = 0;
    st[4] = 0;
    st[5] = 0;
    st[6] = 0;
    st[7] = "";
    return st;
}

sq_edges_step( st, value )
{
    event = "";

    if ( st[0] == -1 )
    {
        st[0] = value;
        event = "init";
    }
    else if ( value != st[0] )
    {
        if ( value == 1 )
        {
            st[2] = st[2] + 1;
            event = "down";
        }
        else
        {
            st[3] = st[3] + 1;
            st[6] = st[1];
            if ( st[1] > st[4] )
                st[4] = st[1];
            event = "up";
        }
        st[0] = value;
    }

    if ( value == 1 )
    {
        st[1] = st[1] + 1;
        st[5] = st[5] + 1;
    }
    else
    {
        st[1] = 0;
    }

    st[7] = event;
    return st;
}
