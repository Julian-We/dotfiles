# Load conda from whichever location this machine uses
for conda_root in $HOME/anaconda3 /opt/anaconda3
    if test -f $conda_root/bin/conda
        eval $conda_root/bin/conda "shell.fish" "hook" $argv | source
        break
    end
end
