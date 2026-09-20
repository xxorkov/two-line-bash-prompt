# two-line-bash-prompt

Two-line bash prompt: clock on the first line, directory and git branch below.
Colors, time format and the directory limit come from `config/prompt.json`.

    git clone https://github.com/xxorkov/two-line-bash-prompt.git
    cd two-line-bash-prompt && ./install.sh && source ~/.bashrc

Checks run with `bash tests/run_tests.sh`. Needs bash 4+; git is optional.
