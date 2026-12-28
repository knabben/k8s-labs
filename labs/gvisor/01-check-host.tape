# Step 1: check the host

Output "01-check-host.gif"

Require runsc

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 400
Set TypingSpeed 40ms
Set WaitTimeout 60s

Type "uname -r" Enter
Wait
Sleep 2s

Type "stat -fc %T /sys/fs/cgroup/" Enter
Wait
Sleep 2s

Type "runsc --version" Enter
Wait
Sleep 4s
