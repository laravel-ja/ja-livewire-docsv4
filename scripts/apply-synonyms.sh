#!/usr/bin/env bash
#
# 用語統一ファイル（terminology-ja.txt / 日本語用語統一.txt）の禁止表記を
# 訳文の散文へ機械的に置き換える。コード（フェンス・字下げコード・行頭<・
# インラインコード・リンクURL・{{…}}・HTMLタグ）は対象外。
#
# 実行: bash scripts/apply-synonyms.sh [--dry-run]
# （翻訳リポジトリのルートで。--dry-run は変更予定ファイルを表示するだけ）

set -euo pipefail
cd "$(dirname "$0")/.." || exit 2
export LC_ALL=C.UTF-8

if [ -f terminology-ja.txt ]; then
    TERMS="terminology-ja.txt"
elif [ -f 日本語用語統一.txt ]; then
    TERMS="日本語用語統一.txt"
else
    echo "用語ファイルがありません" >&2
    exit 2
fi
TDIR="translation-ja"
[ -d "$TDIR" ] || { echo "訳文ディレクトリがありません: $TDIR" >&2; exit 2; }

DRY=0
if [ "${1:-}" = "--dry-run" ]; then
    DRY=1
else
    [ $# -eq 0 ] || { echo "使い方: bash scripts/apply-synonyms.sh [--dry-run]" >&2; exit 2; }
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
changed=0
for f in "$TDIR"/*.md; do
    gawk -v terms="$TERMS" -f scripts/apply-synonyms.awk "$f" > "$tmp"
    if ! cmp -s "$f" "$tmp"; then
        changed=$((changed + 1))
        echo "$f"
        if [ "$DRY" -eq 0 ]; then
            cat "$tmp" > "$f"
        fi
    fi
done
if [ "$DRY" -eq 1 ]; then
    echo "変更予定ファイル: $changed 件（dry-run）"
else
    echo "変更したファイル: $changed 件"
fi
