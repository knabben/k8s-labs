# Step 2: same image, two kernels
# Docker blocks dmesg by default on both runtimes, so it needs SYSLOG here.
# With runc, dmesg prints the first lines of the real host kernel log.

Output "02-two-kernels.gif"

Require docker

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 500
Set TypingSpeed 40ms
Set WaitTimeout 60s

Type "docker run --rm alpine sh -c 'uname -r; cat /proc/version'" Enter
Wait
Sleep 5s

Type "docker run --rm --runtime=runsc alpine sh -c 'uname -r; cat /proc/version; mount | head -4; ip -o addr'" Enter
Wait
Sleep 5s
