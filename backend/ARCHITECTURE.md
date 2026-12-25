# ChoutesOS Rust Installer Backend — Architecture

## Design Goals

1. **Memory Safety**: `#![forbid(unsafe_code)]` enforced workspace-wide; all credentials (`SecretString`, `RecoveryKey`) live in `zeroize::Zeroizing` buffers, are wiped on drop, redact `Debug`, omit `Display`/`Serialize` at compile time, and are never passed via process `argv`.
2. **Explicit, Panic-Free Failure Handling**: Workspace Clippy lints deny `unwrap_used`, `expect_used`, `panic`, `indexing_slicing`, `todo`, `unimplemented`, and `unwrap_in_result`. Every arithmetic operation on disk sectors/bytes uses checked math (`RefusalCode::ArithmeticOverflow`).
3. **Pure Core / Isolated System Boundary**: All ChoutesOS safety rules (CPU x86-64 psABI check, NTFS/BitLocker/hibernation preflight, TOCTOU disk fingerprinting, MBR/GPT alignment, two-copy `KeepFiles`, post-write `verify_written_table`) live in `choutes-installer-core` with zero I/O.
4. **Transactional Rollback**: Every acquired OS resource (LUKS mapper, mountpoints, bind mounts, temp dirs) is pushed onto a deterministic LIFO `RollbackStack` that executes all cleanup steps without short-circuiting and returns a structured `RollbackReport`.

## Workspace Layout

```text
backend/
├── Cargo.toml
├── ARCHITECTURE.md
└── crates/
    ├── choutes-installer-core/     # Pure domain types, zeroizing secrets, FSM, preflight, disk safety planner
    ├── choutes-installer-sys/      # SystemBoundary trait, LinuxSystem (argv-only, bounded I/O), FakeSystem
    ├── choutes-installer-engine/   # 12-stage transactional pipeline + LIFO rollback orchestrator
    └── choutes-installer-daemon/   # Headless CLI + NDJSON (stdin/stdout) IPC server for QML/scripts
```

### Dependency DAG

```text
choutes-installer-daemon
  ├── choutes-installer-engine
  │     ├── choutes-installer-sys
  │     │     └── choutes-installer-core
  │     └── choutes-installer-core
  ├── choutes-installer-sys
  └── choutes-installer-core
```

## Primary Data Flows

1. **Read-Only Probe**:
   `QML/CLI` → `{"cmd":"probe"}` → `DaemonSession` → `SystemBoundary::probe_preflight` + `probe_disks` → deterministic SHA-256 `DiskFingerprint` per disk → `OkProbe`.
2. **Pure Planning (Dry Verification)**:
   `InstallTargetRequest` (carrying `expected_fingerprint`) → `plan_disk()` checks live-media protection, table readability, TOCTOU fingerprint match, preflight shrink blockers, MBR slot/sector limits, and minimum space invariants → immutable `DiskPlan`.
3. **Transactional Install**:
   `InstallSpec` → `InstallOrchestrator::run()` drives the 12-stage pipeline (`Preflight` → `PartitionDisk` → `VerifyPartitionTable` → `SetupEncryption` → `MountFilesystems` → `UnpackRootfs` → `ConfigureBaseSystem` → `ConfigureUserAndLocale` → `ConfigureRecoveryAndTpm` → `InstallBootloader` → `ConfigureDesktop` → `FinalizeAndUnmount`), streaming `ProgressEvent` NDJSON lines. Preflight also reports whether the CPU is x86-64-v3 compatible (verified via `/proc/cpuinfo` level >= 3 and `ld.so --help`).
4. **Failure / Cancellation Recovery**:
   Any stage error or `CancellationToken` signal transitions the FSM `Installing → RollingBack`, drains `RollbackStack` in strict LIFO order (unmount bind mounts → EFI → `/boot` → `/` → `rmdir` → `cryptsetup close`), transitions to `Failed` or `Cancelled`, and emits `RollbackReport`.

## Build, Lint & Test

```bash
cd backend
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
cargo run -p choutes-installer-daemon -- --dry-run probe
```
