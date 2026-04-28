# snapman - Snap MANPATH Manager

A simple script to generate `MANPATH` from snap package man pages.

**This is an AI-collaborative project** - developed with assistance from opencode AI tooling, combining human requirements with AI implementation.

## Problem

Snap packages often include man pages in their installations (under `/snap/<package>/<version>/usr/share/man` or similar), but these are not automatically added to your `MANPATH`. This means `man` can't find them.

## Solution

This script scans `/snap` for man page directories and generates the appropriate `MANPATH`, preferring the `current` symlink when available (so you get man pages from the active version).

## Usage

### Print the generated MANPATH
```bash
./snapman.sh
```

### Set MANPATH in current shell
```bash
source snapman.sh
```

### Permanently add to your shell
Add to your `~/.bashrc` or `~/.zshrc`:
```bash
source /path/to/snapman.sh
```

Or manually set it:
```bash
export MANPATH="$(/path/to/snapman.sh)${MANPATH:+:$MANPATH}"
```

## Example

```bash
$ ./snapman.sh
/snap/ccache/36/share/man:/snap/core18/3002/usr/share/man:/snap/core22/2412/usr/share/man:...

$ man nvtop  # Now works if nvtop is installed via snap!
```

## How it works

1. Scans `/snap` for packages with a `current` symlink (the active version)
2. Finds man directories under those paths (`usr/share/man` or `share/man`)
3. Falls back to scanning all version directories for packages without `current`
4. Outputs a colon-separated `MANPATH`
