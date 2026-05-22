function android-run --description "Launch the Pixel_10_Pro_XL AVD (KVM-accelerated) detached"
    set -l emu $HOME/Android/Sdk/emulator/emulator
    set -l avd Pixel_10_Pro_XL

    if not test -x $emu
        echo "android-run: emulator not found at $emu" >&2
        return 1
    end

    if not test -e /dev/kvm
        echo "android-run: /dev/kvm missing — KVM acceleration unavailable" >&2
        return 1
    end

    nohup $emu -avd $avd $argv >/tmp/android-run.log 2>&1 &
    disown
end
