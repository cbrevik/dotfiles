# name: clearance
# ---------------
# Based on idan. Display the following bits on the left:
# - Virtualenv name (if applicable, see https://github.com/adambrenecki/virtualfish)
# - Current directory name
# - Git branch and dirty state (if inside a git repo)

function _git_branch_name
  echo (command git symbolic-ref HEAD 2> /dev/null | sed -e 's|^refs/heads/||')
end

function _git_is_dirty
  echo (command git status -s --ignore-submodules=dirty 2> /dev/null)
end

function _gh_stack_line
  set -l branch $argv[1]
  test -n "$branch"; or return
  set -l common (command git rev-parse --git-common-dir 2> /dev/null); or return
  set -l f $common/gh-stack
  test -f $f; or return
  contains -- $branch main master develop; and return
  grep -qF "\"$branch\"" $f; or return

  # Only call gh when the stack file, branch or HEAD changes
  set -l key (path mtime $f) $branch (command git rev-parse HEAD 2> /dev/null)
  if test "$key" != "$__gh_stack_key"
    set -g __gh_stack_data (GH_STACK_NO_UPDATE_NOTIFIER=1 command gh stack view --json 2> /dev/null \
      | jq -r '.trunk, (.branches[] | [.name, .isCurrent, .isMerged, .needsRebase] | @tsv)')
    # gh may touch the stack file, so recompute the key after the call
    set -g __gh_stack_key (path mtime $f) $branch (command git rev-parse HEAD 2> /dev/null)
  end
  test (count $__gh_stack_data) -gt 1; or return

  set -l normal (set_color normal)
  set -l dim (set_color brblack)
  set -l out $dim$__gh_stack_data[1]$normal
  set -l total (math (count $__gh_stack_data) - 1)
  set -l pos 0
  set -l i 0
  for line in $__gh_stack_data[2..]
    set i (math $i + 1)
    set -l p (string split \t -- $line)
    set -l name $p[1]
    if test "$p[2]" = true
      set pos $i
      set name (set_color --bold green)"[$name]"$normal
    else if test "$p[3]" = true
      set name $dim$name$normal
    end
    test "$p[4]" = true; and set name $name(set_color yellow)'↻'$normal
    set out $out $dim'→'$normal $name
  end
  echo -n -s '  ' (string join ' ' -- $out) $dim "  $pos/$total" $normal
end

function fish_prompt
  set -l last_status $status

  set -l cyan (set_color cyan)
  set -l yellow (set_color yellow)
  set -l red (set_color red)
  set -l blue (set_color blue)
  set -l green (set_color green)
  set -l normal (set_color normal)

  set -l cwd $blue(pwd | sed "s:^$HOME:~:")

  # Output the prompt, left to right

  # Add a newline before new prompts
  echo -e ''

  # Display [venvname] if in a virtualenv
  if set -q VIRTUAL_ENV
      echo -n -s (set_color -b cyan black) '[' (basename "$VIRTUAL_ENV") ']' $normal ' '
  end

  # Print pwd or full path
  echo -n -s $cwd $normal

  # Show git branch and status
  if [ (_git_branch_name) ]
    set -l git_branch (_git_branch_name)

    if [ (_git_is_dirty) ]
      set git_info '(' $yellow $git_branch "±" $normal ')'
    else
      set git_info '(' $green $git_branch $normal ')'
    end
    echo -n -s ' · ' $git_info $normal
  end

  echo -n -s (set_color blue) (__kube_prompt)

  set -l stack_line (_gh_stack_line (_git_branch_name))
  if test -n "$stack_line"
    echo -e ''
    echo -n -s $stack_line
  end

  set -l prompt_color $red
  if test $last_status = 0
    set prompt_color $normal
  end

  # Terminate with a nice prompt char
  echo -e ''
  echo -e -n -s $prompt_color '∟ ' $normal
end
