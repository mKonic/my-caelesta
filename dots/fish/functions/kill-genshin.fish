function kill-genshin --description 'Force-kill a wedged Genshin + its wine stack by the roots'
    # Why this is needed: the in-process akebi shield patches ntdll.so's NtTerminateProcess to
    # `xor eax,eax; ret`, which blocks mhypbase's kill -- but also the game's OWN clean exit, so a
    # normal quit hangs with the process spinning (telemetry_main + main thread at ~100%). Until the
    # shield is made exit-code-aware, this pulls the whole thing out by the roots.
    set -l killed 0
    for pat in 'GenshinImpact.exe' 'YuanShen.exe'
        if pgrep -f $pat >/dev/null 2>&1
            pkill -9 -f $pat
            set killed 1
        end
    end
    # wineserver holds the prefix; -9 cascades to winedevice.exe and the rest of the wine plumbing.
    if pgrep -x wineserver >/dev/null 2>&1
        pkill -9 -x wineserver
        set killed 1
    end
    sleep 0.4
    # second pass for anything that respawned or ignored the first signal
    for pat in 'GenshinImpact.exe' 'YuanShen.exe' wineserver
        pgrep -f $pat >/dev/null 2>&1; and pkill -9 -f $pat
    end
    if pgrep -f 'GenshinImpact.exe' >/dev/null 2>&1
        echo "kill-genshin: WARNING -- Genshin still alive after two passes:"
        pgrep -af 'GenshinImpact.exe'
        return 1
    end
    if test $killed -eq 1
        echo "kill-genshin: pulled Genshin + wineserver by the roots."
    else
        echo "kill-genshin: nothing running."
    end
end
