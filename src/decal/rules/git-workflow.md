# Git Workflow

## Commit

```
<type>: <description>

<body>
```

- type: feat, fix, refactor, docs, test, chore, perf, ci
- 本文は、このコミットをしていないエンジニアが後から読む前提で書く: **なぜこの実装か**、**他の候補は何だったか**
- 計画書・設計メモ・作業ログ・リスクの検討・検証の証跡は commit せず (頼まれたときを除く)、内容を commit message と PR 説明に書く。git 管理外に置く。README など既存のドキュメントは別で、コードに合わせて更新して commit する
- default branch に直接コミットしない。先にブランチを切る
- attribution (Co-Authored-By、Generated with 等) は付けない
- `git add -A` は計画ファイルや secrets を巻き込みやすい。対象を選んで stage する

## Pull Request

- 説明はブランチ全体 (`git diff <base>...HEAD`) について書く。最新コミットだけの説明にしない
- 説明は日本語で、レビュワーの視点で書く。repo にテンプレートがあれば使い、足りない項目は足す:
  - 何をしているか / 目的 / なぜ必要か
  - 影響範囲 (処理、API など)
  - 動作確認: サービス上でどう操作して、どうなれば OK かをパターン別に列挙する。実施済みと未確認を分ける
- 根拠を説明に載せる: 画面を変えたならスクショか動画、調査したなら測った数値、参考にしたページの URL
- push の前に、追加されるファイルを見る。頼まれていない画像・docs・テストが混ざりやすい
