# Review Feedback

Feedback on [REVIEW.md](REVIEW.md) and on the devcontainer added in the same
commit (`3a4a4ce`). Each finding was checked against `master` (`b77e1ee`); the
files involved are unchanged since the reviewed commit `0a03e79`.

## Planned

### `extract-deploy.sh` deletes the destination (High)

`toolkit/scripts/extract-deploy.sh` runs `rm -rf "$DEST"` on any argument,
including `.` or `$HOME`.

**Plan:** refuse a destination that exists and is not empty; replace it only with
`--force`. The default `./deploy` stays.

**Why:** the script ships in the toolkit for application developers
(`toolkit/README.md`), so a wrong argument deletes their data.

### Pub/sub tests pass without a subscriber (Medium)

`telnet::open` returns `""` on timeout, and tests 04-08 in `tests/ros2/` run the
listener only if the id is not empty. Without telnet they pass on publisher
output alone.

**Plan:** fail the test when `telnet::open` returns `""`, as
`tests/ros2/test99-sros2.exp` already does.

**Why:** these tests are meant to show that a message gets from publisher to
subscriber. A PASS without a subscriber says nothing about that, and CI reports
it as green.

**Done:** branch `lyrical-tests-prompt` (`b7e405e`, "tests: wait for the shell
prompt, fail when it or a node does not come"). Tests 04-08 fail when the
telnet console is not reachable. The same change also makes the tests fail when
the shell prompt or the publisher's output does not come, and waits for a fresh
prompt before typing a command: a CI run had typed the talker into the
previous prompt, and the tests went on without a talker.

### `run-qemu.sh` requires KVM (Medium)

`toolkit/scripts/run-qemu.sh` always passes `-enable-kvm`.

**Plan:** use KVM only when `/dev/kvm` exists and is writable, otherwise fall back
to TCG, the same check as `tests/lib/qemu.exp`.

**Why:** without KVM access (no `/dev/kvm`, a restricted container) QEMU exits
instead of booting. The test harness already handles this; the toolkit script
should behave the same.

### Devcontainer: build from the existing container

`.devcontainer/Dockerfile` is a hand-kept copy of `Docker/26.04/vxbuild` and
`Docker/26.04/vxros2build` (the same base image pin, package lists and library
copies), and it runs as `ubuntu` instead of `wruser`.

**Plan:** a thin `.devcontainer/Dockerfile` with `FROM vxros2build:lyrical`,
built as in the README "Build Docker image", and no package list of its own. It
creates `wruser` the way `Docker/26.04/vxbuild/docker-entrypoint.sh` does,
because that entrypoint creates the user only when the container starts and VS
Code needs it in the image (`remoteUser: wruser`, `updateRemoteUserUID: true`).
Keep the `/wrsdk` mount and `post-create.sh`.

**Why:** one definition of the build environment. The devcontainer is then the
same environment CI and the README use, and it cannot drift from it.

## Not planned

### Stopping the build on a failed ROS 2 patch (Medium)

The finding is correct: `ros2_patch` in `mk/usr/defs.ros2.mk` goes on after a
failed `patch`, and the step can succeed on a partly patched tree.

**Not planned:** the build keeps going when a patch fails. That is a maintainer
decision. The current 26.09 builds apply all patches without failure.

### A test that a rejected patch fails the target

**Not planned:** it tests the behaviour above, which stays as it is. The repo
also has no make-level test harness to put it in.
