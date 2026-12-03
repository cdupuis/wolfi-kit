# Interactive login shells do not read BASH_ENV, so they load the same exports here.
[ ! -r /etc/sandbox-persistent.sh ] || . /etc/sandbox-persistent.sh
