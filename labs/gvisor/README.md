# gVisor: runc vs runsc

Run the same image on runc and on runsc, then look from the host at what
changed.

> Status: outline. The full lab text comes later.

## 1. Docker in WSL2

- Docker Engine inside a WSL2 distro, with systemd enabled
- Check the starting point: kernel version, cgroup v2, default runtime

## 2. Install runsc

- Install from the [gVisor apt repository][install]
- Register the runtime with `sudo runsc install`, then restart Docker
- Confirm that `docker info` lists `runsc` next to `runc`

## 3. Same image, two runtimes

- `docker run --rm --runtime=runc alpine uname -a`
- `docker run --rm --runtime=runsc alpine uname -a`
- Compare the kernel version, `dmesg` and `/proc` in each container

## 4. The Sentry and the Gofer from the host

- Start a long-running container on each runtime
- Find the `runsc-sandbox` (Sentry) and `runsc-gofer` processes with `ps`
- With runc, the workload is a normal host process; with runsc, it runs behind
  the Sentry
- Which part handles syscalls, and which part handles files

## 5. Syscalls with runsc-debug

- Register a second runtime, `runsc-debug`, with `--debug`, `--strace` and
  `--debug-log=/tmp/runsc/`
- Run one short command and read its syscalls in the Sentry log
- Compare with `strace` on the host for the same command under runc

## 6. Checkpoint and restore a Go counter

- A small Go program that prints a number every second, held only in memory
- Build a static binary and an OCI bundle with `runsc spec`
- `runsc run`, `runsc checkpoint --image-path`, then `runsc restore`
- The count continues where it stopped instead of starting from zero

## References

- [gVisor documentation](https://gvisor.dev/docs/)
- [Checkpoint/Restore](https://gvisor.dev/docs/user_guide/checkpoint_restore/)

[install]: https://gvisor.dev/docs/user_guide/install/
