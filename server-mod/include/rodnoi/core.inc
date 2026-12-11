#if defined _RODNOI_CORE_INCLUDED
    #endinput
#endif
#define _RODNOI_CORE_INCLUDED

/*
 * RODNOI RP core bootstrap.
 * Keep this include independent from optional database/plugin APIs until
 * the target CRMP server runtime and plugin ABI are confirmed.
 */

stock RodnoiCore_Init()
{
    print("[RODNOI][CORE] Core module initialized.");
    print("[RODNOI][CORE] Runtime compatibility is not yet configured.");
    return 1;
}

stock RodnoiCore_Shutdown()
{
    print("[RODNOI][CORE] Core module stopped.");
    return 1;
}
