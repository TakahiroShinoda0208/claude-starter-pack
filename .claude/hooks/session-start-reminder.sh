#!/usr/bin/env bash
# セッション開始時のリマインダー
# .claude/rules/ の存在をユーザーと Claude に再認識させる

cat <<'EOF'
【セッション開始チェック】
- .claude/rules/ の4本（organizer / security / output-style / quality-loop）を常時適用
- 前回の未完了タスクがないか memory を確認
- 作業対象のフォルダの CLAUDE.md を読み込む
- 長時間タスクは TodoWrite で中間チェックポイントを設ける
- 完了時に feedback memory の更新を検討
EOF
