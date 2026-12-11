# Global instructions

## Git

- Never push a branch or create a pull request unless I _explicitly_ ask for it in my own words. An approved plan, a work-package doc or a "PR" mentioned in a task description does not count. Stop at local changes (or a local commit, if I asked for one) and let me decide.
- Never add a `Co-Authored-By: Claude` trailer (or any other Claude attribution) to commit messages or PR descriptions.

## Delegated work in Rex

When `REX_BLOCK` is set (I'm in Rex), delegate whenever it pays off: parallel jobs, side tasks, or reading and searching that would clutter this session's context. But run each job in a session I can see, not in a hidden subagent (the Agent tool or workflows), so I can follow the work and step in.

- Start each job as its own `claude` session in a split beside your own pane, so it runs on the side where I'm looking. Split your pane for the first job and split that job's pane for further ones. Don't open a new tab unless I ask. Run `rex skill show` for the details.
- Write the prompt to a file in your scratchpad and launch it from there, so long prompts survive shell quoting. Always pass `--keep-open` (so a crash leaves its error on screen), `-c` with the working directory, and `--label "agent: NAME"` (the `agent:` prefix is how `close-agents` finds them):
  `rex split -b "$REX_BLOCK" --split=right --focus=false --keep-open --label "agent: NAME" -c DIR --json -- sh -c 'claude --permission-mode MODE "$(cat PROMPT_FILE)"'`
- Pass `--permission-mode` matching your own, so the job doesn't stall on a prompt I'm not looking at, and `--model` when a smaller model will do.
- Check that it started: a few seconds after launch, run `rex block call -b BLOCK process` (the `child` should be `claude` and `last_exit` null) and `rex capture -b BLOCK --trim --unwrap | tail` to see it working. If it died, read the captured error, fix it and relaunch before reporting anything to me.
- Give each one a self-contained prompt, and tell it to write its final report to a file in your scratchpad. Watch with Monitor for either the report file or the job's exit: poll `rex block call -b BLOCK process` alongside the file, and report a dead pane or an exit without a report straight away. Then read the report.
- End each job's prompt with this last step, after it writes its report: ask me in its own pane, with its question tool, whether to close the pane ("Keep it open" first, "Close this pane" second). If I choose to close it, it runs `rex block close "$REX_BLOCK"`. When you give me your answer, list the job panes still open by label and remind me that `close-agents` closes them all; close one yourself (`rex block close BLOCK`) only when I ask.
- If you plan more than one round with a job (pairing, follow-ups after its first report), leave the close question out of its prompt. Tell it to write a new report file each round, send each follow-up with `rex send -b BLOCK "TEXT"` and then `rex send-key -b BLOCK Enter`, and only send when its `program_status` is `idle`, not `working` or `blocked`. When the pairing is over, send one last message asking it to ask me whether to close its pane, as above.

## Reviewing changes with Hunk

- After you change code or config files, end with a one-line offer to walk me through the diff in Hunk. Don't offer for trivial one-line edits.
- If I accept, ask me to open `hunk diff` (or `hunk show` for a commit) in a pane beside you, unless one is already open (`hunk session list`). Then use the `hunk-review` skill: steer my view and leave notes on the hunks that matter, not every hunk.
