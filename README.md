# Threads 投稿生成エージェント｜サンプル一式

「AIで別事業を作る」第2回 SNS集客自動化ハンズオン用テンプレ。

## このディレクトリでできること

1. `prompts/01_persona.md` に自分の情報を埋める
2. Claude Code を起動して「`prompts/02_generate_posts.md` の指示で30本生成して」と頼む
3. `output/posts_YYYY-MM.md` に1ヶ月分の投稿が生成される
4. `scripts/publish.sh` または `scripts/publish_from_md.sh` でThreads投稿

## セットアップ

### 1. envファイル準備（Claude Code に直接トークンを送らないため）

```bash
cp .env.example .env
# .env を開いて、Meta設定画面で取得した値を入れる
```

`.env` には以下4つを入れる：

- `THREADS_APP_ID`
- `THREADS_APP_SECRET`
- `THREADS_ACCESS_TOKEN`（長期トークン）
- `THREADS_USER_ID`

### 2. Claude Code 起動

```bash
cd 03_Claude_Code_サンプル一式
claude
```

Claude Codeが `CLAUDE.md` を読んでプロジェクトのルールを把握します。

### 3. ペルソナ入力

`prompts/01_persona.md` を開いて全項目を埋める。
**口調サンプル3本は必須**。雑に書くと「誰でも書ける投稿」しか出てきません。

### 4. 投稿生成

Claude Codeに：

```
prompts/01_persona.md と prompts/02_generate_posts.md を読んで、
今月分のThreads投稿を30本生成して output/posts_2026-05.md に保存して
```

→ 数分で30本生成されます。

### 5. 投稿確認

`output/posts_2026-05.md` を開いて30本を目視チェック。
気に入らないものは「投稿05だけ作り直して」とClaudeに頼めばOK。

### 6. Threadsに投稿

**1本ずつ確認しながら投稿（推奨）：**

```bash
./scripts/publish_from_md.sh output/posts_2026-05.md 1
```

→ 本文プレビュー → `y` で投稿実行

**直接本文を渡して投稿：**

```bash
./scripts/publish.sh "今日もお疲れさまでした"
```

## 月次運用フロー

```
月初 (30分)
  ├─ prompts/01_persona.md を見直し（季節要因・今月伝えたいこと更新）
  ├─ Claude Codeで30本生成
  └─ output/posts_YYYY-MM.md に保存

毎朝 (2分)
  └─ ./scripts/publish_from_md.sh で1本投稿

月末 (10分)
  └─ 伸びた投稿を 01_persona.md の「勝ちパターン」に追記 → 来月の精度UP
```

## ファイル構成

```
03_Claude_Code_サンプル一式/
├── CLAUDE.md              ← Claude Codeのプロジェクトルール
├── README.md              ← このファイル
├── .env.example           ← APIキーのテンプレート
├── .gitignore             ← .envと生成物を除外
├── prompts/
│   ├── 01_persona.md      ← 自分の情報（ここを埋める）
│   └── 02_generate_posts.md ← 生成指示プロンプト
├── scripts/
│   ├── publish.sh             ← 本文を直接渡して投稿
│   └── publish_from_md.sh     ← MDから抽出して投稿
└── output/
    └── posts_YYYY-MM.md   ← 生成された投稿（自動作成）
```

## トラブルシューティング

| エラー | 原因 | 対処 |
|---|---|---|
| `.env ファイルが見つかりません` | .env未作成 | `.env.example` をコピーして値を入れる |
| `THREADS_ACCESS_TOKEN ... 設定されていません` | トークン未入力 | `.env` を開いて長期トークンを貼る |
| `Invalid OAuth access token` | トークン期限切れ | Meta設定画面で再生成（60日有効） |
| `(#10) Application does not have permission` | テスター承認漏れ | PDFのSTEP 19を再確認 |

## セキュリティ注意

- `.env` は **絶対に git に上げない**（.gitignoreで除外済み）
- アクセストークンは **絶対にClaude Codeのチャットに直接貼らない**
- スクショに含めるときは必ずトークン部分をマスク

---

**作成：株式会社PROST「AIで別事業を作る」講座 第2回 SNS集客自動化**
