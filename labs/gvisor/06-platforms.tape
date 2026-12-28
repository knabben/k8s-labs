# Step 6 (optional): systrap and KVM
# Uses the runsc-kvm runtime (--platform=kvm) and needs /dev/kvm.
# dd with bs=1 makes two syscalls per byte, so its speed shows the syscall cost.

Output "06-platforms.gif"

Require docker

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 700
Set TypingSpeed 40ms
Set WaitTimeout 60s

Type "ls -l /dev/kvm" Enter
Wait
Sleep 1s

Type "docker run --rm --runtime=runc alpine dd if=/dev/zero of=/dev/null bs=1 count=500000" Enter
Wait
Sleep 2s

Type "docker run --rm --runtime=runsc alpine dd if=/dev/zero of=/dev/null bs=1 count=500000" Enter
Wait
Sleep 2s

Type "docker run --rm --runtime=runsc-kvm alpine dd if=/dev/zero of=/dev/null bs=1 count=500000" Enter
Wait
Sleep 5s
