// Probe-only diagnostic: which local / imported function names resolve.
main() {}

init()
{
    level thread sq_diag();
}

sq_diag()
{
    wait 1;
    rows = [];
    add_row(rows, "a");
    sq_log("SQDIAG add_row=" + rows.size);
    rows2 = [];
    field(rows2, "b");
    sq_log("SQDIAG field=" + rows2.size);
    rows3 = [];
    sq_field(rows3, "c");
    sq_log("SQDIAG sq_field=" + rows3.size);
    sq_log("SQDIAG version=" + scripts\zm\_savequit_schema::version());
    sq_log("SQDIAG fields=" + scripts\zm\_savequit_schema::fields().size);
    sq_log("SQDIAG fp=" + scripts\zm\_savequit_codec::fingerprint());
    sq_log("SQDIAG done");
}

add_row(rows, value)
{
    rows[rows.size] = value;
}

field(rows, value)
{
    rows[rows.size] = value;
}

sq_field(rows, value)
{
    rows[rows.size] = value;
}

sq_log(message)
{
    logprint(message + "\n");
    iprintln("^2" + message);
}
