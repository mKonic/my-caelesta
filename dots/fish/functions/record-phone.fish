function record-phone --description "Record the connected Android device to ~/Videos/<model>/ via scrcpy (AV1, no playback)"
    # 1. Pick the first fully-connected ADB device (skips "unauthorized"/"offline" and daemon chatter)
    set -l devices (adb devices | awk '$2 == "device" { print $1 }')

    if test (count $devices) -eq 0
        echo "record-phone: no ADB device connected — check your scrcpy wireless connection" >&2
        return 1
    end

    set -l device $devices[1]
    if test (count $devices) -gt 1
        echo "record-phone: $(count $devices) devices attached, using $device" >&2
    end

    # 2. Name the folder after the phone model — the wireless ip:port changes every reconnect
    set -l model (adb -s $device shell getprop ro.product.model 2>/dev/null | string trim)
    test -n "$model"; or set model (string replace -a ':' '_' $device)

    # 3. Resolve the videos dir (xdg-user-dir returns $HOME when unconfigured)
    set -l videos (xdg-user-dir VIDEOS 2>/dev/null)
    if test -z "$videos" -o "$videos" = "$HOME"
        set videos $HOME/Videos
    end

    set -l outdir $videos/$model
    mkdir -p $outdir; or return 1

    set -l filename $outdir/"rec_"$model"_"(date "+%Y%m%d-%H%M%S")".mkv"

    echo "Recording $model ($device)"
    echo "  -> $filename"
    echo "  Press Ctrl+C to stop."

    # -s targets the device explicitly, so -e/--select-tcpip is both redundant and rejected
    scrcpy -s $device \
        --video-codec=av1 \
        --video-bit-rate=16M \
        --no-playback \
        --no-window \
        --record=$filename $argv

    if test -f $filename
        echo "Saved $filename ("(du -h $filename | cut -f1)")"
    end
end
