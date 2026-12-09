function gmd --description "Diff several git repos in one Beyond Compare folder compare. Usage: gmd [-b BASE] [REPO...]"
    # Left: each repo's changed files at the merge-base with BASE (default origin/main).
    # Right: symlinks to the working tree files (committed, uncommitted and untracked
    # changes), so edits made in Beyond Compare land in the repos.
    argparse h/help 'b/base=' -- $argv
    or return 2
    if set -q _flag_help
        echo "Usage: gmd [-b BASE] [REPO...]   (default BASE origin/main, default REPO .)"
        return
    end
    set -l base origin/main
    set -q _flag_base; and set base $_flag_base
    set -l repos $argv
    test (count $repos) -eq 0; and set repos .

    set -l tmp (mktemp -d -t gmd)
    mkdir -p $tmp/base $tmp/work
    for repo in $repos
        set repo (path resolve $repo)
        set -l name (path basename $repo)
        set -l mb (git -C $repo merge-base $base HEAD)
        or begin
            echo "gmd: no merge-base with $base in $repo" >&2
            continue
        end
        set -l files (begin
                git -C $repo diff --name-only $mb
                git -C $repo ls-files --others --exclude-standard
            end | sort -u)
        for f in $files
            if git -C $repo cat-file -e "$mb:$f" 2>/dev/null
                mkdir -p (path dirname $tmp/base/$name/$f)
                git -C $repo show "$mb:$f" >$tmp/base/$name/$f
            end
            if test -e $repo/$f
                mkdir -p (path dirname $tmp/work/$name/$f)
                ln -s $repo/$f $tmp/work/$name/$f
            end
        end
    end
    # bcomp waits until the comparison is closed, so the temp folder can go afterwards.
    bcomp $tmp/base $tmp/work
    rm -rf $tmp
end
