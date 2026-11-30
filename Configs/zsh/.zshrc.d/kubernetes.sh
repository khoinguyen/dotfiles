[[ $OSTYPE == darwin* ]] || return  # macOS only
export AWS_PROFILE=ampup-sso

export TOOLS_PATH="$HOME/Workspace/tools"
export PATH="/Users/khoinguyen/Workspace/tools:$PATH"
export PATH="/Users/khoinguyen/Workspace/tools/confluent_cli/bin:$PATH"
export PATH="/Users/khoinguyen/Workspace/tools/tempo:$PATH"

# FluxCD
#. <(flux completion zsh)
