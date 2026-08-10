function run-tos --description 'Boot the installed tOS disk (run-tos install: (re)install from the live ISO)'
    set -l dir ~/dev/os/tOS
    set -l disk $dir/tosdisk.qcow2
    set -l iso $dir/build/tos.iso
    set -l net -netdev user,id=n0 -device e1000,netdev=n0   # NIC so `tos sync` / the repo work
    # Match `make run-uefi`: drive the kernel's virtio_gpu (real modeset + 1080p host scanout)
    # instead of QEMU's default std-VGA, and name the window so the Hypr ws4 fullscreen rule catches it.
    set -l gpu -device virtio-vga,xres=1920,yres=1080 -name tOS
    # The virtio-tablet is tOS's PRIMARY pointer (absolute): the guest maps its ABS axes to
    # pixels, QEMU composites the guest cursor, twm turns on the HW cursor plane. PS/2 = fallback.
    set -l tablet -device virtio-tablet-pci

    if test "$argv[1]" = install
        if not test -e $iso
            echo "run-tos: $iso not found — run 'make iso' in $dir first" >&2
            return 1
        end
        echo "Booting the live tOS installer. In the desktop, open Installer (dock) →"
        echo "pick '$disk' (virtio0) → Install. When it finishes, quit and run 'run-tos'."
        qemu-system-x86_64 -enable-kvm -m 4G -smp 4 -cpu host \
            $gpu $tablet \
            -cdrom $iso -boot d \
            -drive file=$disk,format=qcow2,if=virtio \
            $net
    else
        if not test -e $disk
            echo "run-tos: $disk not found" >&2
            return 1
        end
        qemu-system-x86_64 -enable-kvm -m 4G -smp 4 -cpu host \
            $gpu $tablet \
            -drive file=$disk,format=qcow2 \
            $net
    end
end
