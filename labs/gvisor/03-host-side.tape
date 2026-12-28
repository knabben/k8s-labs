# Step 3: the Sentry and the Gofer, seen from the host
# The runc workload is a normal host process. The runsc one is not listed:
# only its Sentry (runsc-sandbox) and Gofer (runsc-gofer) are.

Output "03-host-side.gif"

Require docker

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 400
Set TypingSpeed 40ms
Set WaitTimeout 60s

Type "docker run -d --rm --name step3-runsc --runtime=runsc alpine sleep 1002" Enter
Wait
Sleep 1s

Type "ps -eo pid,user,args | grep 'sleep 1002'" Enter
Wait
Sleep 3s

Type "ps -eo pid,user,args | grep '[r]unsc-' | cut -c1-80" Enter
Wait
Sleep 3s

Type "docker exec step3-runsc ps" Enter
Wait
Sleep 4s

Hide
Type "docker rm -f step3-runc step3-runsc" Enter
Wait
