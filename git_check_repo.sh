#!/bin/bash
# Same idea as git_check_computer.sh, but only for the repo you are currently in.
# Exits 0 when nothing is needed, 1 when a git action is needed, 2 when not in a repo.

check_repo_needs_git_changes() {
  local directory branch upstream status counts ahead behind
  local untracked=0 unstaged=0 staged=0 needed=0

  if ! directory=$(git rev-parse --show-toplevel 2>/dev/null); then
    echo "not inside a git working tree: $PWD" >&2
    return 2
  fi
  # run from the top so results cover the whole repo, not just the current folder
  if ! status=$(git -C "$directory" status --porcelain --untracked-files=normal); then
    echo "unable to read git status at: $directory" >&2
    return 2
  fi

  # porcelain lines are "XY path": X is the staged state, Y is the unstaged state
  while IFS= read -r line
  do
    case "$line" in
      "") continue ;;
      "??"*) untracked=$((untracked + 1)); continue ;;
    esac
    [ "${line:0:1}" != " " ] && staged=$((staged + 1))
    [ "${line:1:1}" != " " ] && unstaged=$((unstaged + 1))
  done <<< "$status"

  [ "$untracked" -gt 0 ] && needed=1 && echo "git action needed, files not tracked: $untracked"
  [ "$unstaged" -gt 0 ] && needed=1 && echo "git action needed, changes not staged: $unstaged"
  [ "$staged" -gt 0 ] && needed=1 && echo "git action needed, changes not committed: $staged"

  if ! branch=$(git symbolic-ref --quiet --short HEAD); then
    needed=1
    branch="(detached HEAD)"
    echo "git action needed, not on a branch (detached HEAD)"
  elif ! git rev-parse --verify --quiet HEAD >/dev/null; then
    needed=1
    echo "git action needed, no commits yet on: $branch"
  else
    # prefer the configured upstream, otherwise fall back to origin/<branch>
    upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null) || upstream="origin/$branch"
    if counts=$(git rev-list --left-right --count "HEAD...$upstream" -- 2>/dev/null); then
      read -r ahead behind <<< "$counts"
      [ "$ahead" -gt 0 ] && needed=1 && echo "git action needed, commits not pushed to $upstream: $ahead"
      [ "$behind" -gt 0 ] && needed=1 && echo "git action needed, commits not pulled from $upstream: $behind"
    else
      needed=1
      echo "git action needed, branch has no remote branch: $branch"
    fi
  fi

  [ "$needed" -eq 0 ] && echo "no git action needed: $directory ($branch)"
  return "$needed"
}

check_repo_needs_git_changes
