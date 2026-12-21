# Git Check Computer

Find the git projects on your computer that have work you forgot to commit or push.

It looks for:
1) files not tracked
2) changes not staged
3) changes not committed
4) branches that differ from origin (not pushed or not pulled)

It only reports. It never commits, pushes, pulls or changes your projects.

## Quick start

Try it without installing anything:

```bash
# check every repo on your computer
bash <(curl -s https://raw.githubusercontent.com/MichaelDimmitt/git_check_computer/master/git_check_computer.sh)

# check only the repo you are in
bash <(curl -s https://raw.githubusercontent.com/MichaelDimmitt/git_check_computer/master/git_check_repo.sh)
```

## Which script do I want?

| Script | Checks | Platform |
|---|---|---|
| `git_check_computer.sh` | every repo in the folders you choose | 💻 macOS, 🐧 Linux |
| `git_check_repo.sh` | only the repo you are in | 💻 macOS, 🐧 Linux |
| `git_check_computer.ps1` | every repo in the folders you choose, or only the current one with `-CurrentRepo` | Windows PowerShell |

Remote results are only as fresh as your last `git fetch`. The bash scripts never fetch for you;
the PowerShell script does if you add `-Fetch`.

## Install

```bash
git clone https://github.com/MichaelDimmitt/git_check_computer.git ~/git_check_computer
git config --global alias.check-computer '!bash ~/git_check_computer/git_check_computer.sh'
git config --global alias.check-repo '!bash ~/git_check_computer/git_check_repo.sh'
```

Now `git check-computer` and `git check-repo` work from any repo, in any terminal.
If you clone somewhere else, change the paths to match.

## Check every repo

```bash
bash git_check_computer.sh
```

**The first run** asks which folders to search:
- Type folder names relative to your home directory, separated by spaces: `Desktop projects`, not `~/Desktop`.
- Press enter with no input to search your whole home directory. This may take a few minutes.

The repos it finds are saved to `~/.persist.txt`, so later runs are much faster.

**Later runs** ask whether to update that list. Press `u` to search again, or any other key to continue.
Newly cloned repos are not checked until you update the list.

Example output:

```
git action needed, files not tracked at: /Users/you/projects/blog
git action needed, local differs at: /Users/you/projects/blog
git action needed, remote differs at: /Users/you/projects/api
```

| Message | Meaning |
|---|---|
| `files not tracked` | there are new files git does not know about |
| `local differs` | tracked files have changes that are not committed |
| `remote differs` | the current branch does not match `origin/<branch>`, or is not on origin at all |

Repos with nothing to do are not listed. Run `git check-repo` inside a listed repo for more detail.

## Check only the current repo

```bash
git check-repo
```

This works from any folder inside the repo, with no prompt and no saved list. Example output:

```
git action needed, files not tracked: 1
git action needed, changes not staged: 2
git action needed, commits not pushed to origin/master: 1
```

| Message | Usual next step |
|---|---|
| `files not tracked` | `git add <file>`, or add it to `.gitignore` |
| `changes not staged` | `git add <file>` |
| `changes not committed` | `git commit` |
| `commits not pushed` | `git push` |
| `commits not pulled` | `git pull` |
| `branch has no remote branch` | `git push -u origin <branch>` |
| `no commits yet` | make your first commit |
| `not on a branch (detached HEAD)` | `git switch <branch>` |

It exits with 0 when nothing is needed, 1 when a git action is needed and 2 when the check could not run,
such as when you are not in a repo.

## Windows PowerShell

Scan the C drive with:

```powershell
.\git_check_computer.ps1 -Path C:\
```

Check only the repo you are in, from any folder inside it:

```powershell
C:\path\to\git_check_computer.ps1 -CurrentRepo
```

This does not read or change the saved list of repos. It exits with 0 when nothing is needed,
1 when a git action is needed and 2 when you are not in a repo.

| Option | What it does |
|---|---|
| `-CurrentRepo` | check only the current repo; can be combined with `-Fetch` but not the other options |
| `-Path` | folders to search; your user folder is the default |
| `-Update` | search again and refresh the saved list of repos |
| `-Fetch` | run `git fetch` in each repo before comparing |
| `-ExcludeDirectoryName` | replace the default list of folder names to skip |

A run with `-Path` also refreshes the saved list; later runs without `-Path` reuse it.
Standard Windows, application-data and dependency directories are skipped by default.

## How it works

1) `git_check_computer.sh` uses the `find` command to locate every `.git` directory in the folders you chose.
2) Paths containing `Library` are left out.
3) The rest are saved to `~/.persist.txt`. Delete that file to start over.
4) Each repo on the list is checked on its current branch only.

## Demonstration

Use the existing persist file:

![use-existing-persist-file-take2](https://user-images.githubusercontent.com/11463275/97744153-21044080-1abd-11eb-9a4a-3e21a4992f7b.gif)

Create the persist file:

![update-persist-file](https://user-images.githubusercontent.com/11463275/97929687-aeeb6000-1d37-11eb-8053-e4084f577c49.gif)

## Linting

For contributors: the shell and PowerShell scripts are linted by a pre-commit
hook. It is opt in, so enable it once per clone:

```sh
git config core.hooksPath .githooks
```

The hook lints only the files you staged, and lints the staged content rather
than the working tree, so a partially staged file is judged by what is actually
about to be committed.

| File | Linter | Install |
| --- | --- | --- |
| `*.sh` | [shellcheck](https://github.com/koalaman/shellcheck) | `brew install shellcheck` |
| `*.ps1` | [PSScriptAnalyzer](https://github.com/PowerShell/PSScriptAnalyzer) | `pwsh -Command "Install-Module PSScriptAnalyzer -Scope CurrentUser"` |

A linter that is not installed produces a warning and is skipped, so you are
never blocked from committing by a tool you do not have. Bypass the hook
entirely with `git commit --no-verify`.

Rule exclusions for PSScriptAnalyzer live in `PSScriptAnalyzerSettings.psd1`.
Note that PSScriptAnalyzer discovers that file automatically, so a bare
`Invoke-ScriptAnalyzer` run near it is already filtered; use `-Settings @{}` to
see unfiltered results.

To run the linters by hand:

```sh
shellcheck git_check_computer.sh git_check_repo.sh .githooks/pre-commit
pwsh -Command "Invoke-ScriptAnalyzer -Path ./git_check_computer.ps1"
```

## Support

If you want support for your platform, please open an issue.

See also: [my-bashrc-git-overrides](https://github.com/MichaelDimmitt/my-bashrc-git-overrides)
