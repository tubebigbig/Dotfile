#!/bin/bash
# =====================================================
#  新電腦一行安裝：
#    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/tubebigbig/Dotfile/main/bootstrap.sh)"
#
#  會做三件事：
#    1. 沒有 Homebrew 就先裝（順便裝 Xcode Command Line Tools，才有 git）
#    2. 把這個 repo clone 到 ~/Dotfile（已經有就 git pull）
#    3. 執行 ~/Dotfile/install.sh
# =====================================================
set -euo pipefail

REPO_URL="${DOTFILE_REPO:-https://github.com/tubebigbig/Dotfile.git}"
DEST="${DOTFILE_DIR:-$HOME/Dotfile}"

if [[ ! -x /opt/homebrew/bin/brew && ! -x /usr/local/bin/brew ]]; then
  echo "==> Installing Homebrew (asks for your password; also installs Xcode Command Line Tools)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [[ -d "$DEST/.git" ]]; then
  echo "==> Updating $DEST"
  git -C "$DEST" pull --ff-only || echo "    (could not fast-forward; using the local copy as is)"
else
  echo "==> Cloning $REPO_URL to $DEST"
  git clone "$REPO_URL" "$DEST"
fi

exec "$DEST/install.sh" "$@"
