#!/bin/sh
# ymi release packager: build a binary archive for the host/target and optionally a source archive.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(sed -n 's/^pub const APP_VERSION: str = "\(.*\)"/\1/p' "$ROOT/src/cli_output.blood" | head -n 1)
if [ -z "$VERSION" ]; then
    echo "无法从 src/cli_output.blood 读取 APP_VERSION" >&2
    exit 1
fi

TARGET=""
LABEL=""
SOURCE=0

usage() {
    cat <<'EOF'
用法: packaging/build-release.sh [选项]
  --target TRIPLE   传给 blood build --target 的目标三元组（可选）
  --label LABEL     产物标签，如 macos-arm64 / macos-x64 / linux-x64 / linux-arm64 / windows-x64
  --source          同时/单独生成源码包（单独使用且无 --target/--label 时仅打包源码）
  -h, --help        显示本帮助

默认按当前主机构建二进制并生成 tar.gz（Windows 标签生成 zip）。
产物输出到 dist/v<APP_VERSION>/，并生成 SHA256SUMS.txt。
示例:
  packaging/build-release.sh
  packaging/build-release.sh --target x86_64-apple-darwin --label macos-x64
  packaging/build-release.sh --source
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --target)
            [ $# -ge 2 ] || { echo "--target 缺少参数" >&2; exit 2; }
            TARGET=$2; shift 2;;
        --label)
            [ $# -ge 2 ] || { echo "--label 缺少参数" >&2; exit 2; }
            LABEL=$2; shift 2;;
        --source) SOURCE=1; shift;;
        -h|--help) usage; exit 0;;
        *) echo "未知参数: $1" >&2; usage >&2; exit 2;;
    esac
done

SOURCE_ONLY=0
if [ "$SOURCE" -eq 1 ] && [ -z "$TARGET" ] && [ -z "$LABEL" ]; then
    SOURCE_ONLY=1
fi
if [ "$SOURCE_ONLY" -eq 0 ]; then
    OS=$(uname -s)
    ARCH=$(uname -m)
    if [ -z "$LABEL" ]; then
        case "$TARGET" in
            aarch64-apple-darwin|arm64-apple-darwin|arm64-apple-macosx*) LABEL=macos-arm64;;
            x86_64-apple-darwin|x86_64-apple-macosx*) LABEL=macos-x64;;
            x86_64-unknown-linux-gnu|x86_64-unknown-linux-musl) LABEL=linux-x64;;
            aarch64-unknown-linux-gnu|aarch64-unknown-linux-musl) LABEL=linux-arm64;;
            x86_64-pc-windows-msvc) LABEL=windows-x64;;
        esac
    fi
    if [ -z "$LABEL" ]; then
        case "$OS:$ARCH" in
            Darwin:arm64) LABEL=macos-arm64;;
            Darwin:x86_64) LABEL=macos-x64;;
            Linux:x86_64) LABEL=linux-x64;;
            Linux:aarch64|Linux:arm64) LABEL=linux-arm64;;
            MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) LABEL=windows-x64;;
            *) echo "无法识别主机平台 $OS/$ARCH，请用 --label 指定" >&2; exit 1;;
        esac
    fi
fi

DIST="$ROOT/dist/v$VERSION"
mkdir -p "$DIST"

if command -v shasum >/dev/null 2>&1; then
    SHASUM="shasum -a 256"
elif command -v sha256sum >/dev/null 2>&1; then
    SHASUM="sha256sum"
else
    echo "需要 shasum 或 sha256sum 计算校验和" >&2
    exit 1
fi

hash_of() {
    $SHASUM "$1" | awk '{print $1}'
}

write_sums() {
    tmp="$DIST/.SHA256SUMS.tmp"
    : > "$tmp"
    for f in "$DIST"/ymi-v"$VERSION"-*.tar.gz "$DIST"/ymi-v"$VERSION"-*.zip; do
        [ -f "$f" ] || continue
        printf '%s  %s\n' "$(hash_of "$f")" "$(basename "$f")" >> "$tmp"
    done
    sort -k 2 "$tmp" > "$DIST/SHA256SUMS.txt"
    rm -f "$tmp"
}

if [ "$SOURCE_ONLY" -eq 0 ]; then
    if [ ! -x "$ROOT/blood" ]; then
        echo "未找到 $ROOT/blood 环境护栏脚本（固定 Blood 0.0.25）" >&2
        exit 1
    fi
    case "$LABEL" in
        ''|*[!a-z0-9-]*) echo "标签只能包含小写字母、数字和连字符: $LABEL" >&2; exit 1;;
    esac
    STAGE="$DIST/.stage-$LABEL"
    rm -rf "$STAGE"
    PKG="ymi-v$VERSION-$LABEL"
    mkdir -p "$STAGE/$PKG"
    EXT=""
    case "$LABEL" in windows-*) EXT=.exe;; esac
    BIN="$STAGE/$PKG/ymi$EXT"
    echo "构建 $PKG${TARGET:+ (target=$TARGET)}"
    if [ -n "$TARGET" ]; then
        (cd "$ROOT" && "$ROOT/blood" build ymi_blood.main --target "$TARGET" -o "$BIN")
    else
        (cd "$ROOT" && "$ROOT/blood" build ymi_blood.main -o "$BIN")
    fi
    cp "$ROOT/README.md" "$ROOT/LICENSE" "$STAGE/$PKG/"
    case "$LABEL" in
        windows-*)
            command -v zip >/dev/null 2>&1 || { echo "生成 Windows zip 需要 zip" >&2; exit 1; }
            (cd "$STAGE" && zip -qr "$DIST/$PKG.zip" "$PKG")
            echo "已生成 $DIST/$PKG.zip"
            ;;
        *)
            tar -czf "$DIST/$PKG.tar.gz" -C "$STAGE" "$PKG"
            echo "已生成 $DIST/$PKG.tar.gz"
            ;;
    esac
    rm -rf "$STAGE"
fi

if [ "$SOURCE" -eq 1 ]; then
    if [ -n "$(cd "$ROOT" && git status --porcelain 2>/dev/null || true)" ]; then
        echo "提示: 工作区有未提交改动，源码包将取自当前 HEAD" >&2
    fi
    (cd "$ROOT" && git archive --format=tar.gz --prefix="ymi-v$VERSION/" -o "$DIST/ymi-v$VERSION-source.tar.gz" HEAD)
    echo "已生成 $DIST/ymi-v$VERSION-source.tar.gz"
fi

write_sums
echo "校验和已写入 $DIST/SHA256SUMS.txt"
