# Step 4: who answers the syscalls
# Uses the runsc-debug runtime (--debug --strace --debug-log=/tmp/runsc/).
# Tracing a runc container from the host needs root, so this traces the same
# command on the host: under runc its syscalls reach the same host kernel.

Output "04-syscalls.gif"

Require docker
Require strace

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 400
Set TypingSpeed 40ms
Set WaitTimeout 60s

Type "docker run --rm --runtime=runsc-debug alpine echo hello" Enter
Wait
Sleep 1s

Type "log=$(ls -t /tmp/runsc/*.boot.txt | head -1)" Enter
Wait
Type "grep 'write(' $log | grep hello | cut -c1-160" Enter
Wait
Sleep 5s
