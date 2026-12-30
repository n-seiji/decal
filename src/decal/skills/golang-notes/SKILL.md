---
name: golang-notes
description: Use when writing or reviewing Go code or tests. Holds the maintainer's conventions, the idioms that depend on the Go version, and common pitfalls.
---

# Go notes

## 規約

[Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) に従う。整形は gofmt / goimports に任せ、スタイルは議論しない。

- interface は使う側の package に小さく定義する。mock のためだけに切らず、実装の公開 API でテストできるように設計する
- 鍵・トークン・nonce は `crypto/rand` で作る (`rand.Text()`。バイト列が要るときや Go 1.24 未満では `rand.Read` + `encoding/hex` / `base64`)。`math/rand` は推測できるので、短命のキーでも使わない
- 静的解析は gosec (`gosec ./...`)
- テストは標準の `go test` で table-driven に書き、`-race` を付けて走らせる。失敗メッセージは got → want の順で入力も入れる (失敗を調べるのは書いた本人とは限らない)
- 新しい package には runnable な Example (`func ExampleX()`) を入れる。godoc に出て、コンパイルでも検証される

The rest depends on the Go version or is easy to get subtly wrong. Check the module's `go` directive before applying.

## Before Go 1.22

- Loop variables are shared across iterations. Add `i, url := i, url` inside the loop before starting a goroutine (e.g. `errgroup`'s `g.Go`), and `tt := tt` before `t.Parallel()` in a table test.

## Go 1.24+

- `t.Context()` replaces `context.Background()` in tests.
- `b.Loop()` replaces `for i := 0; i < b.N; i++`: setup before the loop is excluded from the timing and the compiler cannot optimize the call away. On older toolchains, call `b.ResetTimer()` after setup.

## Go 1.25+

- `testing/synctest` runs the test in a bubble with a fake clock. Timers fire as soon as every goroutine in the bubble is blocked, so a timeout test is instant and deterministic. Wrap the body in `synctest.Test(t, func(t *testing.T) {...})`, use `synctest.Wait()` to let goroutines settle, and `time.Sleep` to advance the clock.

## Gotchas

- `t.Parallel()` pauses a subtest until the parent function returns. Anything the parent tears down must be registered with `t.Cleanup`, not `defer`.
- In-memory SQLite: call `db.SetMaxOpenConns(1)`; each pooled connection would otherwise get its own empty database.
- Graceful shutdown: after `signal.NotifyContext` fires, call `stop()` so a second signal kills the process. The `sigCtx` is already cancelled, so hang the shutdown deadline off `context.WithoutCancel(sigCtx)`.
- A goroutine that sends a single result on an unbuffered channel leaks once the receiver gives up. Use a buffer of one.
- Compare benchmarks with `benchstat` over several `-count` repetitions; one run is noise.
