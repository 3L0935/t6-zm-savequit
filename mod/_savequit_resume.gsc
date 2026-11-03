// Compatibility entry for the historical restore probe. The main hook owns
// the only round gate and chains the map callback.
install(mode)
{
    return scripts\zm\_savequit_main::arm();
}
