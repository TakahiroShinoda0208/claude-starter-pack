# メモリシステム

Claude Code の **会話を横断する永続記憶** の運用ルール。

このディレクトリは、Claude が「次の会話でも覚えていてほしい情報」を蓄積する場所。

---

## なぜメモリが必要か

Claude Code はデフォルトでは **会話のたびに記憶がリセット** される。前回の合意・好み・経緯を毎回説明し直す必要がある。

これを解決するのが auto memory システム。**ファイルとして書き残し、次のセッションで Claude が自分で読み込む**ことで、継続性を作る。

ただし、何でもメモリに書くと:
- 検索性が下がる
- 古い情報がノイズになる
- 何が書いてあるか把握できなくなる

そこで **4 つの型に分けて書く** 規律が必要になる。

---

## メモリの 4 つの型

| 型 | 何を書くか | 寿命 |
|---|---|---|
| **user** | ユーザーの役割・経験・好み | 長い |
| **feedback** | 「こう振る舞え／こう振る舞うな」の指示 | 長い |
| **project** | 期限・経緯・関係者など、コードから読めない事実 | 短い〜中 |
| **reference** | 外部システムへのポインタ | 中〜長 |

### user 型: ユーザー像
- データサイエンティスト
- Go 10年、React 初学
- 朝型、午前中に重い作業をしたい

### feedback 型: 振る舞いの指示（**重要**）
- 「mock を使わずに統合テストを書く」
- 「サマリーは箇条書きで」
- **必ず Why と How to apply を書く**

例:
```markdown
---
name: feedback-no-mock-db
description: 統合テストで DB を mock しない
metadata:
  type: feedback
---

統合テストで DB を mock せず、実際の DB に接続する。

**Why:** 前期に mock テストが全部通っていたのに本番マイグレーションで壊れた。

**How to apply:** `tests/integration/` 配下のテストを書くとき。単体テストは mock OK。
```

### project 型: コードから読めない事実
- 「2026-03-05 以降はマージ凍結」
- 「auth リライトの動機は legal/compliance」
- **相対日付（明日、来週）は絶対日付に変換して保存**

### reference 型: 外部システムへのポインタ
- 「バグは Linear の INGEST プロジェクト」
- 「dashboard は grafana.internal/d/api-latency」

---

## ファイルの書き方

各メモリは独立した Markdown ファイルにする。frontmatter で型を明示する。

```markdown
---
name: {{short-kebab-case-slug}}
description: {{one-line summary}}
metadata:
  type: {{user | feedback | project | reference}}
---

{{memory content}}

feedback / project の場合は必ず以下を含める:
**Why:** ...
**How to apply:** ...
```

関連メモリへのリンクは `[[other-slug]]` 形式で書く。

---

## MEMORY.md（索引）

`MEMORY.md` は索引のみ。各メモリへの参照を **1 行ずつ** 書く。

```markdown
# MEMORY INDEX

## user
- [user-role.md](user-role.md) — 役割・経験のサマリー

## feedback
- [feedback-no-mock-db.md](feedback-no-mock-db.md) — DB を mock しない

## project
- [project-merge-freeze.md](project-merge-freeze.md) — 2026-03-05 マージ凍結

## reference
- [reference-linear-ingest.md](reference-linear-ingest.md) — バグは Linear INGEST
```

各行は ~150 文字以内、`- [タイトル](file.md) — 一行の hook` の形式。

---

## 何を書いて、何を書かないか

### 書くもの
- ユーザーの役割・好み・知識領域
- 「こう振る舞え／こう振る舞うな」の指示
- 期限・経緯・関係者など、コードから読めない事実
- 外部システムの場所（URL、プロジェクトID）
- 失敗の根本原因と回避策
- 非自明な判断（次回も同じ判断をしたい）

### 書かないもの
- コードを読めば分かるパターン・命名規則・アーキテクチャ
- git log / git blame で分かる履歴・誰がいつ変更したか
- デバッグの解決策（コードに直接書く、commit message に書く）
- すでに CLAUDE.md に書いてあること
- 一時的なタスクの進捗（→ TodoWrite を使う）

> 💡 ユーザーが「○○ を保存して」と言ったとしても、書かないものに該当するなら **「何が surprising / non-obvious だったか聞き返す**」のが良い運用。

---

## 運用ルール

### 書くタイミング
- ユーザーから新しい指示・好みを聞いた
- 非自明な判断をユーザーが承認した
- 失敗から学びを得た
- 外部システムの場所を初めて知った

### 読むタイミング
- セッション開始時（自動）
- 似た過去の判断が必要なとき
- ユーザーが「覚えてる？」と聞いたとき

### 更新タイミング
- 古くなった情報を見つけた → 削除
- 似たメモリが複数ある → 統合
- 月 1 回、`MEMORY.md` を見直す

### 検証ルール
- メモリが「○○ ファイルがある」と主張していても、参照前に存在を確認する
- メモリが現状と矛盾するなら、現状を優先しメモリを更新する
- メモリは「**書かれた時点での真実**」であり、現在も正しい保証はない

---

## 初期状態

このスターターパックには **空の `MEMORY.md`** のみが含まれる。

実際の運用で書き始めること。最初の 1 件は user 型を推奨（自己紹介をメモリに保存する）。
