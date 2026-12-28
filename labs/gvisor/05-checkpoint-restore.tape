# Step 5: checkpoint a counter and restore it
# runsc does not support checkpoint and restore in rootless mode, so this tape
# calls sudo. Run 'sudo -v' first if sudo asks for a password.
# The counter lives only in memory: after the restore it continues.

Output "05-checkpoint-restore.gif"

Require docker
Require runsc

Set Shell "bash"
Set FontSize 20
Set Width 1200
Set Height 700
Set TypingSpeed 40ms
Set WaitTimeout 60s

Hide
Type "cd $(mktemp -d) && mkdir -p bundle/rootfs img" Enter
Type "c=$(docker create alpine); docker export $c | tar -xf - -C bundle/rootfs; docker rm $c" Enter
Wait
Type `runsc spec --bundle bundle -- sh -c 'n=0; while true; do n=$((n+1)); echo count=$n; sleep 1; done'` Enter
Wait
Type "clear" Enter
Show

Type "sudo runsc run --bundle $PWD/bundle counter > run1.log < /dev/null &" Enter
Sleep 6s

Type "sudo runsc checkpoint --image-path=$PWD/img counter" Enter
Wait
Type "tail -3 run1.log" Enter
Wait
Type "ls -lh img" Enter
Wait
Sleep 3s

Type "sudo runsc restore --bundle $PWD/bundle --image-path=$PWD/img counter2 > run2.log < /dev/null &" Enter
Sleep 5s

Type "head -3 run2.log" Enter
Wait
Sleep 5s

Hide
Type "sudo runsc kill counter2 KILL" Enter
Wait
