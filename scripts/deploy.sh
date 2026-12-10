#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
mode=${1:---dry-run}
remote=${DEPLOY_REMOTE:-devops}
case "$mode" in
    --dry-run) options=(--dry-run --itemize-changes) ;;
    --apply)
        if [[ -n $(git status --porcelain -- site/) ]]; then
            echo 'Commit changes to site/ before deployment.' >&2
            exit 1
        fi
        options=(--itemize-changes)
        ;;
    *) echo 'Usage: deploy.sh [--dry-run|--apply]' >&2; exit 2 ;;
esac
rsync -avz --delete --chmod=D755,F644 "${options[@]}" site/ "$remote:/var/www/devops-site/"
