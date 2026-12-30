---
name: typescript-notes
description: Use when writing or reviewing TypeScript or JavaScript, including React screens and their tests. Holds the maintainer's conventions for functions, types, error handling, state, and tests.
---

# TypeScript / JavaScript

リポジトリの規約と食い違ったら、リポジトリに従う。

## 書き方

### 関数と export

- 関数はアロー関数で定義する (`const fn = () => {}`)。React コンポーネントも同じ。`function` を使うのは generator (`function*`) だけで、他で使うなら理由をコメントに書く
- テストしやすく切り出す: 必要なデータはすべて引数で受け、副作用 (API 呼び出し、DOM 操作) は純粋なロジックと分ける
- 他のファイルから import されるものだけを export する。テストのために内部の関数を export しない (公開 API 経由でテストする)。`type` / `interface` と barrel file (`index.ts`) の re-export は例外
- 外部から来るデータは Zod で検証してから型を付ける

### 命名

- hooks のファイル名は kebab-case の `use-<名前>.ts` (`use-debounce.ts`)
- 新規ディレクトリは kebab-case。他のファイルは、その repo の既存に合わせる (repo ごとに PascalCase と kebab-case が混在している)
- 真偽値は `is` / `has` / `can` / `should` で始め、否定形 (`isDisabled`) より肯定形を選ぶ

### 型

- `any` を使わない。型が分からないときは具体的な型を定義し、境界で受けるときだけ `unknown` + 型ガード / Zod。どうしても要るときは理由のコメントと lint の抑制コメントを両方書き、型変換は `as unknown as T` にする
- `unknown` は境界で受けてすぐ絞る。引数・戻り値・state・props の型として持ち回らない
- `enum` は使わない。実行時のコードが増えて tree-shaking が効きにくく、`const enum` は `isolatedModules` で問題を起こす。union 型か `as const` にする
- 戻り値を nullable にする前に、例外を投げることを考える (`findUser(): User | null` より、見つからなければ投げる `getUser(): User`)。`?.` が続くなら根元で非 null を保証する
- オブジェクトの型は、プロパティごとではなく大元に `Readonly<{ ... }>` を付ける (props、引数、戻り値)。配列は `readonly T[]` で受け渡し、`sort` などはコピーしてから使う。例外は、宣言の直後に組み立てるローカルの一時変数と、`readonly` を受け付けない外部ライブラリの型

### feature 構成 (React)

feature 単位でディレクトリを切るときは、ロジックと UI を分ける。

```
features/<domain>/
├── api.ts              # API 通信 (hooks)
├── schemas.ts          # Zod などの検証
├── types.ts
├── lib/<役割>.ts       # データ変換・計算・検証 (純粋関数。1 ファイル 1 役割)
├── hooks/use-<名前>.ts # フォームや UI の状態
└── components/<名前>.tsx  # 表示に専念する
```

## 画面

- API は OpenAPI の定義から orval で型と hook を生成し、TanStack Query で繋ぐ。手で叩かない
- Tailwind は design token を使う。任意値と色の直書きをしない
- UI は細部まで見る (重複表示、余計な文言、高さのがたつき、余白)
- 同じ役割の既存の画面に見た目と動きを合わせる。Figma があればそれに合わせる
- 要らない要素を削る。タイトル、説明文、戻るボタン、枠線、影は、無くて困るかを先に考える
- 状態が変わって高さや中身が変わるときは、アニメーションで繋ぐ。データの有無や読み込みで表示領域の大きさを変えない
- 一部の条件を変えただけで画面全体が取り直しにならないよう、コンポーネントを取得の単位で切る
- `export default` は使わない。routing のファイルなど、枠組みが求める所だけ例外
- `useMemo` / `useEffect` / `eslint-disable` は、無くせないかを先に考える
- 変更に関係しないコンポーネントは触らない

### 状態

- API から来るデータはデータフェッチライブラリで持つ。`useState` や Context に入れ直さない
- ブラウザバックやリンク共有で再現したい状態 (フィルタ、ページ、ソート、タブ) は URL の search params に置く
- Context は更新頻度が低いもの (テーマ、認証情報) だけ。頻繁に変わる値を置くと再レンダリングが広がる。props drilling は、コンポーネント分割か query hook の直接呼び出しで解く
- グローバル Store (Redux Toolkit / Zustand / Jotai など) は、サーバー状態と URL 状態を切り出したあとでも要るときだけ入れる

## エラー

### エラーの種類ごとの扱い

| エラー | 扱い |
|--------|------|
| サーバーエラー (5xx) | throw して Error Boundary に伝播し、リカバリ UI を出す |
| クライアントエラー (4xx) | コンポーネント内で `isError` / `error` を見てインライン表示する |
| バックグラウンドの refetch 失敗 | stale なデータを残したままトーストで知らせる |
| mutation のエラー | `onError` で処理し、利用者にフィードバックを返す |

データフェッチライブラリの既定の設定でこの振り分けをする (TanStack Query なら `throwOnError: (err) => err.status >= 500`)。自動リトライは query で 3 回程度、mutation は 0 回。

### Error Boundary (React)

- ページ単位 (ルートレイアウト) とセクション単位 (パネルなど) に階層的に置く
- fallback UI には「リトライ」ボタンを入れ、利用者が戻れる経路を必ず用意する

### try/catch

- 呼び出しの境界で 1 回だけ書く。深い関数でそのつど書かない

## テスト

- Unit / Component は Vitest か Jest + Testing Library で、ソースと同じ階層の `*.test.ts(x)`。E2E は Playwright で `e2e/` に置き、クリティカルなユーザーフローだけを対象にする
- 自動生成コードと型定義だけのファイルにはテストを書かない。生成コードを使う側をテストする
- hooks やコンポーネントを直接モックしない。HTTP は境界で差し替え、モックは必要最小限にする
- データフェッチライブラリを使うコンポーネントのテストには、プロバイダ (`QueryClientProvider` など) のラッパーを用意する
- `describe` は対象 (関数名、コンポーネント名、機能名)、`it` は「〜の場合、〜になる」と条件と結果を利用者から見た振る舞いで書く (内部の関数名や state 名は書かない)
