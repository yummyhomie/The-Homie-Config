{ hostname, host, type, ... }:
{
# bashrc
  programs.bash = {
    enable = true;
    initExtra = ''
      #PS1="$green\u@\h$end $yellow\@$end $purple\w$end: "
      PS1='\[\e[38;5;93;1m\][\[\e[38;5;202m\]\h\[\e[0m\] \[\e[38;5;208;1m\]\A\[\e[0m\] \[\e[38;5;214;1m\]\w\[\e[38;5;93m\]]\[\e[0m\] '
      
      alias ls='ls --color=auto'
      alias grep='grep --color=auto'

      alias edit='vim ~/The-Homie-Config/programs/home/shared-configs/${type}.nix'
      alias nixos='sudo vim ~/The-Homie-Config/programs/nixos/shared-configs/${type}.nix'
      alias flake='vim ~/The-Homie-Config/flake.nix'
      
      alias re='nh os switch ~/The-Homie-Config -H ${hostname}'
      alias sw='nh home switch ~/The-Homie-Config -c ${hostname}'
      alias bo='re && sw'
      alias config='vim ~/The-Homie-Config/machines/${host}/config.nix'
      alias home='vim ~/The-Homie-Config/machines/${host}/home.nix'

      alias bash='vim ~/The-Homie-Config/programs/home/bash.nix'
      alias ni='vim ~/The-Homie-Config/programs/wm-niri/config.kdl'
      alias stylix='vim ~/The-Homie-Config/programs/home/stylix-home.nix'
      alias yam='vim ~/The-Homie-Config/programs/home/yambar.nix'
      alias hacking='vim ~/The-Homie-Config/programs/home/hacking.nix'

      alias up='sudo systemctl start wg-quick-airvpn'
      alias down='sudo systemctl stop wg-quick-airvpn'

      alias disk='df -h /'

      alias hosts='vim ~/The-Homie-Config/programs/nixos/hosts.nix'
    '';
  };
}
