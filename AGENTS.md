# Repository Guidelines

## Project Structure & Module Organization
`vectrix` is a rendering-first math library forked from JOML and now organized by capability:
- Three jar modules: `vectrix-core`, `vectrix-render`, `vectrix-signal`; `docs/package-map.md` lists each one's packages. Paths below are under `vectrix-core/` unless noted.
- `src/main/java/org/dynamisengine/vectrix/core`: scalar-safe vector/matrix/quaternion primitives.
- `src/main/java/org/dynamisengine/vectrix/affine`, `.../soa`, `.../simd`: transform kernels, SoA containers, Vector API paths.
- `src/main/java/org/dynamisengine/vectrix/geometry`, `.../simd`: culling/intersections, the SIMD switch; `vectrix-render/.../gpu`: packing and compression.
- `vectrix-*/src/test/java/org/dynamisengine/vectrix/test`: each jar's unit and parity tests; `vectrix-tests/`: the tests that span the jars.
- `vectrix-tests/src/bench/java/org/dynamisengine/vectrix/bench` and `vectrix-tests/src/jmh/java`: JMH benchmarks.

## Build, Test, and Development Commands
- `mvn -q test`: run all JUnit tests.
- `mvn -q verify`: full validation (style + tests + packaging).
- `mvn -q clean package -Pbench -DskipTests`: build `vectrix-tests/target/benchmarks.jar`.
- `./scripts/bench-run.sh`: run benchmark suite (CSV output in `target/benchmarks/`).
- Example smoke run:
  `java --add-modules jdk.incubator.vector -jar target/benchmarks.jar ".*FrustumCullingBenchmark.*" -f 0 -wi 1 -i 1`

## Coding Style & Naming Conventions
- Java, 4-space indentation, no tabs.
- Keep existing license headers and JCP preprocessor guards (`// #ifdef ...`).
- Mirror established type suffixes (`*f`, `*d`, `*i`, `*L`; read-only `*c`).
- Prefer explicit package placement by domain (`core`, `affine`, `geometry`, `gpu`, `soa`, `simd`), not by feature branch.

## Testing Guidelines
- Framework: JUnit 5 (Surefire).
- Name tests `*Test` and colocate coverage with changed APIs.
- For SIMD or fast-mode changes, add scalar parity tests and edge-case coverage (NaN, zero-length, opposite vectors, large batches).
- Performance-sensitive changes should include/extend JMH benchmarks in `vectrix-tests/src/bench/java/org/dynamisengine/vectrix/bench`.

## Commit & Pull Request Guidelines
- Commit messages: imperative and scoped (example: `Add Affine4f SIMD multiply benchmark`).
- Keep one concern per commit (API, perf kernel, test, docs).
- PRs should include:
  - behavior change summary,
  - benchmark deltas for hot-path changes,
  - exact validation commands run (for example `mvn -q test`),
  - notes on FAST vs STRICT behavior if touched.

## Recoverable checkpoints for commissioned work

1. **Commit on a dedicated branch.** For each commission that changes repository files, use a dedicated branch for the work. Before handoff, review the diff, stage only the intended files and commit completed work. Preserve unrelated edits and other contributors’ work. Record the base, branch, commit and tree IDs, validation performed and outstanding issues. Read-only work needs no empty commit.

2. **Push a recoverable checkpoint when permitted.** Push the reviewed commit to its dedicated branch on the verified GitHub remote before declaring completion, even while architectural acceptance is pending. Keep unfinished or unaccepted work off default and release branches. A checkpoint grants no merge, release or deployment approval. Check destination visibility, newly reachable history, sensitive material and CI effects before pushing. Respect explicit no-commit or no-push instructions, private work, disabled remotes, protected workloads and repository rules. Do not bypass restrictions through another clone. If publication is restricted, preserve an authorized private recovery copy where possible and report what remains local, unverified or deferred.

3. **Verify recovery independently.** Read back the exact remote ref, fetch it into a fresh independent repository without local object sharing, and compare the fetched commit and root tree IDs with the intended local IDs. Verify that intended files can be restored and disclose any external payloads still required. Record the remote, ref, both IDs, verification time and result in the handoff. A successful push alone is insufficient. Report any mismatch or missing recovery evidence explicitly and withhold a verified-backup claim until resolved.
