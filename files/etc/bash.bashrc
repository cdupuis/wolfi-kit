# Interactive non-login shells do not read BASH_ENV either.
[ ! -r /etc/sandbox-persistent.sh ] || . /etc/sandbox-persistent.sh
