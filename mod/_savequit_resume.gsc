// Compatibility entry for the historical restore probe. The main hook owns
// the only round gate and chains the map callback.
install(mode)
{
    if (mode != "resume") return 0;
    if (!scripts\zm\_savequit_main::arm()) return 0;
    return scripts\zm\_savequit_integration::set_intent( "resume" );
}
