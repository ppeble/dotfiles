# Initialize rbenv
eval "$(rbenv init -)"

# Add $HOME/bin to path
export PATH="$HOME/bin:$PATH"

# Pip/Python3 bin path
export PATH="$HOME/Library/Python/3.7/bin:$PATH"

# Go bin directory
export PATH=$PATH:$(go env GOPATH)/bin

# Add /usr/local/bin
export PATH=$PATH:/usr/local/bin/

# Set up kubectl krew
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# Set up homebrew curl
export PATH="/opt/homebrew/opt/curl/bin:$PATH"

# Homebrew make
export PATH="/opt/homebrew/opt/make/libexec/gnubin:$PATH"

# Add istioctl
export PATH="$HOME/.istioctl/bin:$PATH"

# Brew autocomplete
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh/site-functions:$FPATH
fi

#OktaAWSCLI
if [[ -f "$HOME/.okta/bash_functions" ]]; then
    . "$HOME/.okta/bash_functions"
fi

if [[ -d "$HOME/.okta/bin" && ":$PATH:" != *":$HOME/.okta/bin:"* ]]; then
    PATH="$HOME/.okta/bin:$PATH"
fi

# Adding this based on ember-app README
export PKG_CONFIG_PATH="/usr/local/opt/libffi/lib/pkgconfig"

# Path to your oh-my-zsh installation.
export ZSH="/Users/ppeble/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/robbyrussell/oh-my-zsh/wiki/Themes
ZSH_THEME="simple"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

plugins=(
  git
  history
  docker
)

source $ZSH/oh-my-zsh.sh

# My personal settings
set -o vi
export DEV_DIR='/Users/ppeble/dev'

# Only call compinit if the zcompdump is at least a day old
if [ $(date +'%j') != $(/usr/bin/stat -f '%Sm' -t '%j' ${ZDOTDIR:-$HOME}/.zcompdump) ]; then
  compinit
else
  compinit -C
fi

# Custom aliases and functions
alias ll='ls -ltr'
alias lla='ls -ltra'
alias v='vim'
alias nv='nvim'
alias zshrc_edit='nvim ~/.zshrc'
alias zshrc_reload='source ~/.zshrc'
alias zshrc_backup='cp ~/.zshrc ~/Dropbox/.'

## Navigation
alias dev='cd $DEV_DIR'
alias devp='cd $DEV_DIR/ppeble'

## git
alias add-ssh-keys='ssh-add --apple-use-keychain ~/.ssh/id_rsa; ssh-add --apple-use-keychain ~/.ssh/acdevops-admin.pem; ssh-add --apple-use-keychain ~/.ssh/staging-elk.pem; ssh-add --apple-use-keychain ~/.ssh/staging-admin.pem; ssh-add --apple-use-keychain ~/.ssh/admin.pem; ssh-add --apple-use-keychain ~/.ssh/platformsvc_prod.pem;'
alias gum='git checkout master; git pull'
alias gurm='gurb master'
alias gurd='gurb develop'

function gurb() {
  if [ "$#" -eq 0 ]; then
    echo "You must provide a branch!"
    return;
  fi

  branch=$1

  echo "Rebasing '$branch' from upstream to origin version ..."

  git checkout $branch;
  lrc=$?;
  if ((lrc!=0)); then
    echo "Failed to checkout '$branch'!";
    return $lrc;
  fi

  git fetch upstream;
  lrc=$?;
  if ((lrc!=0)); then
    echo "Failed to fetch from upstream!";
    return $lrc;
  fi

  git rebase upstream/$branch;
  lrc=$?;
  if ((lrc!=0)); then
    echo "Failed on rebase upstream/$branch!";
    return $lrc;
  fi

  git push origin $branch
}

function gar_github() {
  git remote add upstream git@github.com:$1/$2.git;
}


alias reset-ssh-agent='ssh-add -D'

## go
alias gohome='cd ~/dev/go'
alias gcov='gocov convert test.cov | gocov-html > test-cov.html'
alias swagger="docker run --rm -it  --user $(id -u):$(id -g) -e GOPATH=$HOME/go:/go -v $HOME:$HOME -w $(pwd) quay.io/goswagger/swagger"

## entr
alias tgcur="ls -d * | entr -c -s 'go test ./.'"

## Docker
alias ds='docker stats'
alias dcp='docker-compose ps'
alias dmenv_localdev='eval $(docker-machine env)'
alias dmenv_minikube='eval $(minikube docker-env)'
alias dmstart='docker-machine start default'
alias dmstop='docker-machine stop'

## Terraform
function tf() {
  terraform $@
}

# Initializers and other configs
export NVM_DIR="$HOME/.nvm"

# Lazy load
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  NODE_GLOBALS=(`find $NVM_DIR/versions/node -maxdepth 3 -type l -wholename '*/bin/*' | xargs -n1 basename | sort | uniq`)
  NODE_GLOBALS+=("node")
  NODE_GLOBALS+=("nvm")

  # Lazy-loading nvm + npm on node globals
  load_nvm () {
    [[ -o interactive ]] && echo "🚨 NVM not loaded! Loading now..." >&2
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # this loads nvm
    # bash_completion calls compdef, which blows up in non-interactive shells
    # (Claude Code hooks) where the snapshot leaves $_comps empty
    [[ -o interactive ]] && [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
  }

  # Making node global trigger the lazy loading
  for cmd in "${NODE_GLOBALS[@]}"; do
    eval "${cmd}(){ unset -f ${NODE_GLOBALS}; load_nvm; ${cmd} \$@ }"
  done

  unset cmd NODE_GLOBALS
fi


# add Pulumi to the PATH
export PATH=$PATH:$HOME/.pulumi/bin

export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# Adding direnv setup
eval "$(direnv hook zsh)"

export PATH="$HOME/.poetry/bin:$PATH"

# phpbrew
#[[ -e ~/.phpbrew/bashrc ]] && source ~/.phpbrew/bashrc

# Local-only config, never synced.
[[ -f ~/.zshrc.private ]] && source ~/.zshrc.private

export PATH="$PATH:/Users/ppeble/.local/bin"

# Maven path crap
export PATH="$PATH:/Users/ppeble/bin/apache-maven-3.9.3/bin"

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="/Users/ppeble/.sdkman"
[[ -s "/Users/ppeble/.sdkman/bin/sdkman-init.sh" ]] && source "/Users/ppeble/.sdkman/bin/sdkman-init.sh"
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

# bun completions
[ -s "/Users/ppeble/.bun/_bun" ] && source "/Users/ppeble/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# added by harness installer
export PATH="$HOME/.local/bin:$PATH"

