# Repository Review

Reviewed the project structure and core build, package, SDK-overlay, toolkit,
test, documentation, Docker, and CI paths at `0a03e79` on `review/repository`.

## Findings

### High: `extract-deploy.sh` recursively deletes the caller-supplied destination

[`toolkit/scripts/extract-deploy.sh`](toolkit/scripts/extract-deploy.sh#L11)
accepts an arbitrary destination path, then unconditionally runs
`rm -rf "$DEST"` at [line 16](toolkit/scripts/extract-deploy.sh#L16). A mistaken
argument such as `.` or a directory containing unrelated files erases that
directory before extraction. There is no guard against dangerous paths or
confirmation that the destination is safe to replace.

**Recommendation:** refuse existing destinations by default, or validate the
canonical destination and require an explicit opt-in before removing it.

### Medium: ROS 2 patch failures can be masked by later successful patches

[`mk/usr/defs.ros2.mk`](mk/usr/defs.ros2.mk#L27) loops through packages and their
patch files, but does not stop or return immediately when `patch` fails
([lines 32–37](mk/usr/defs.ros2.mk#L32)). A failed patch followed by a successful
patch can leave the loop with a success exit status, allowing the build to
continue with a partially patched source tree.

**Recommendation:** fail immediately on any failed `cd` or `patch` command and
add a test that verifies a rejected patch makes the target fail.

### Medium: Pub/sub tests can pass without starting the subscriber

[`telnet::open`](tests/lib/telnet.exp#L24) returns an empty string on timeout
([lines 30–38](tests/lib/telnet.exp#L30)). The ROS 2 talker tests, for example
[`test04-talker.exp`](tests/ros2/test04-talker.exp#L18), only run the listener
inside `if {$tid ne ""}` and otherwise proceed to stop the talker. The test is
then reported as passing after observing publisher output, even though no
subscriber ran and pub/sub communication was not verified. The same pattern is
used by tests 05–08.

**Recommendation:** fail the test when `telnet::open` returns empty, as
`test99-sros2.exp` already does.

### Medium: `run-qemu.sh` requires KVM without checking or falling back

[`toolkit/scripts/run-qemu.sh`](toolkit/scripts/run-qemu.sh#L63) always starts
QEMU with `-enable-kvm`. On hosts without accessible `/dev/kvm` (or when running
inside a restricted container), QEMU exits instead of using TCG. The main test
harness already checks KVM availability and falls back to TCG.

**Recommendation:** use the same KVM availability check and TCG fallback as
`tests/lib/qemu.exp`.

## Validation and limits

- Shell syntax check: passed for all tracked shell scripts.
- Python syntax check: passed for all 7 tracked Python files.
- Tcl completeness check: passed for all 17 Expect/Tcl files.
- `git diff --check`: passed.
- QEMU, Expect, and telnet are installed. A VxWorks SDK and `ros2.img` are not
  present in this workspace, so target integration tests could not be run.
