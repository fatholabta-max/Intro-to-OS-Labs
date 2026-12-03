# Lab 4 Answers: Linux & Shell (srv01)

## Part 0: Briefing and setup
- **Q1:** The first `bash -c` prints `child sees: []` (empty) and the second prints `child sees: [srv01]`, because `export` makes the variable available to child processes whereas an unexported shell variable stays local to the current shell.
- **Q2:** `export PATH="$PATH:$HOME/lab4/tools"` — it adds the `tools` directory to `$PATH` so the shell searches it for executable commands by name.
- **Q3:** Never put `.` (current directory) in `$PATH` for security reasons (a malicious or unintended executable in a directory could be run accidentally). Run local scripts using `./mytool`.
- **Q4:** `!!` repeats the last command; `Ctrl+R` searches command history backwards interactively.

## Part 1: Streams, pipes and filters
- **Q1:** `/etc/hostname` went into `out.txt` (stdout, fd 1) and `ls: cannot access '/nonexistent': No such file or directory` went into `err.txt` (stderr, fd 2).
- **Q2:** The second command (`2>&1 > b.txt`) printed the error to the screen because `2>&1` made stderr point to whatever stdout pointed to *at that moment* (the terminal), and then `> b.txt` redirected only stdout to `b.txt`.
- **Q3:** `ls /nonexistent /etc/hostname &> all.txt`
- **Q4:** 24 requests total; 5 unique client IPs (`wc -l server.log` and `awk '{print $2}' server.log | sort -u | wc -l`).
- **Q5:** Most frequent status code is `200` (7 times). Command: `awk '{print $5}' server.log | sort | uniq -c | sort -rn`.
- **Q6:** IP `10.0.0.9` produced 403 errors, 7 times (`awk '$5==403 {print $2}' server.log | sort | uniq -c`).
- **Q7:** `/missing.html` and `/old/page.html` (`awk '$5==404 {print $4}' server.log | sort -u`).
- **Q8:** 3 server error requests (status 500 or higher): `awk '$5>=500' server.log | wc -l`.
- **Q9:** `grep -E ' [45][0-9]{2}$' server.log | wc -l` (13 lines).
- **Q10:** 3 POST requests (`awk '$3=="POST"' server.log | wc -l`); 5 lines logged between 08:04 and 08:06 inclusive (`grep -E '^08:0[4-6]:' server.log | wc -l`).
- **Q11:** `awk '{print $2}' server.log | sort | uniq -c | sort -rn | tee ipcount.txt | head -n 1` (`10.0.0.9` sent the most: 7 requests).
- **Q12:** `sed 's/10\.0\.0\./net-/g' server.log > anon.log && grep -c 'net-9' anon.log` (7 lines).

## Part 2: find, inodes and links
- **Q1:** `find . -name "*.log"`
- **Q2:** `find . -type f -size +2k`
- **Q3:** `find . -mtime +7`
- **Q4:** `find . -name "*.tmp" -mtime +7 -exec rm {} \; && find . -name "*.tmp"`
- **Q5:** `find . -name "*.log" -exec wc -c {} \; | sort -n`
- **Q6:** `notes.txt` and `hard.txt` share the same inode number; link count `2` means two directory entries (hard links) point to that same inode/data.
- **Q7:** First character is `l`, meaning a symbolic link.
- **Q8:** `cat hard.txt` prints `version 1` because the hard link points directly to the inode whose link count is still 1; `cat soft.txt` fails (`No such file or directory`) because the symlink points to the deleted path `notes.txt`.
- **Q9:** Config: `/etc`; logs/spools: `/var/log` and `/var/spool`; user home folders: `/home`; temporary files: `/tmp`.
- **Q10:** On modern Ubuntu, `/bin` is a symbolic link (`l`) pointing to `usr/bin`.

## Part 3: Users and permissions
- **Q1:** `root` UID is `0`. Regular users: `awk -F: '$3 >= 1000 && $3 < 60000 {print $1}' /etc/passwd`.
- **Q2:** `tester` login shell is `/bin/bash` (check `/etc/passwd`); count of nologin accounts: `grep -c 'nologin' /etc/passwd`.
- **Q3:** `/etc/group`.
- **Q4:** Mode `2770`: `2` = setgid on directory (new files inherit group `labteam`), `7` = owner `rwx`, `7` = group `rwx`, `0` = others `---`. Shown by `s` in group execute position (`drwxrws---`).
- **Q5:** `tester` could delete `mine.txt` first because the directory had group write permission (`w`) without the sticky bit; after `chmod 3770` (adding sticky bit `1`), only the file owner, directory owner, or root can delete/rename files in it. Shown by `T` in `drwxrws--T`.
- **Q6:** `-rw-r-----` is `640`; `rwxr-x---` is `750`. With `umask 027`, new files get `640` (`666 - 027`).
- **Q7:**
  ```bash
  sudo rm -rf /tmp/team
  sudo deluser --remove-home tester
  sudo groupdel labteam
  ```
## Part 4: Runaway processes
- **Q1:** The `nice -n 10` process uses the least CPU. `NI` is the nice value (priority adjustment), and `N` in `RN` means low-priority (`niced`) runnable process.
- **Q2:** Plain `kill` sends `SIGTERM` (15); `kill -9` sends `SIGKILL` (9).
- **Q3:** Try `SIGTERM` (15) first so the process can clean up open files, flush buffers, and exit gracefully; `SIGKILL` (9) terminates immediately without cleanup.
- **Q4:** `pgrep -c yes` prints `0` and `echo $?` prints `1` (exit status 1 means no matching processes were found).
- **Q5:** The `available` column in `free -h` shows memory available for starting new apps without swapping. Load average numbers are over the last 1, 5, and 15 minutes.
- **Q6:** `kill -9 %1` would not print `caught SIGTERM, cleaning up` because `SIGKILL` cannot be caught or ignored by `trap`.

## Part 5: Automation and system checks
- **Q1:** `if [ $# -eq 0 ]; then` — missing space after `[` caused `[$#: command not found`.
- **Q2:** `count = 0` had spaces around `=`, causing `count: command not found` (fix: `count=0`).
- **Q3:** `if [ -d "$dir" ); then` used `)` instead of `]`, causing `[: missing ']'`.
- **Q4:** `~/backups` did not exist and `tar` errors went to `2> /dev/null`, hiding the failure while `count` was incremented anyway. Fix by adding `mkdir -p "$HOME/backups"` and incrementing `count` only on success.
- **Q5:** `[ "$count" -gt 0 ] && exit 0 || exit 1`
- **Q6:** `systemctl is-active cron` prints `active` and returns exit status `0` when active.
- **Q7:** `ip -brief addr` shows the IP address assigned to the main interface (e.g., `enp0s3` / `eth0` / `wlan0`).
- **Q8:** `t` = TCP, `u` = UDP, `l` = listening sockets, `n` = numeric ports/addresses instead of resolving names.

## Part 6: Final challenge
1. `awk '$5==403 {print $2}' server.log | sort | uniq -c | awk '$1 > 3 {print $2, $1}' > suspects.txt`
2. `yes > /dev/null &` -> `renice -n 15 -p $!` -> `kill $!` -> `pgrep yes; echo $?`
3. `tar -czf evidence.tar.gz server.log suspects.txt && tar -tzf evidence.tar.gz`
4. `ln server.log server.bak && ls -li server.log server.bak`
5. `block.sh` checks `$# -ne 1` (exit 2 to stderr), checks `grep -qw "$1" suspects.txt` (prints `<IP> is a suspect: BLOCK`, exit 0; else prints `<IP> is not a suspect`, exit 1).

## Course quiz
1. Normal programs run in user mode and cannot access hardware directly; they use system calls to ask the kernel (in kernel mode) to perform disk I/O safely.
2. The shell parses `ls -l`, searches `$PATH` for `ls`, forks a child process, calls `execve` to run `ls`, which uses system calls to read directory/file metadata and write output to stdout, while the shell waits for its exit status.
3. Administrators use SSH for encrypted remote administration; `sshd` listens on port `22` by default.
4. `ls -l` and `stat` show file type and permissions; `rw-r-----` means owner can read/write, group can read, others have no permissions.
5. Hard links point directly to the same inode and survive deletion of the original name; symbolic links store a path string and break if the target is removed.
6. `uniq` only collapses/counts adjacent identical lines, so `sort` is needed first to group identical usernames together.
7. `R` = running/runnable, `S` = interruptible sleep, `T` = stopped, `Z` = zombie. `Ctrl+Z` sends `SIGTSTP` to move a foreground job to state `T`.
8. Preprocessing, compilation (to assembly), assembly (to object code), and linking.
9. `systemctl` (start/stop/enable/status) and `journalctl` (view service logs).

## Homework (Part B)
- **Q4:** `find /var/log -type f -size +100k 2>/dev/null | wc -l`
- **Q5:** `du -sh ~/* 2>/dev/null | sort -rh | head -n 5`
- **Q6:** A hard link is another name pointing to the exact same inode (data stays until all hard links are removed), whereas a symbolic link points to a path and becomes a broken link if that target path is deleted. Example: `ln a.txt a_hard.txt` vs `ln -s a.txt a_soft.txt`.
