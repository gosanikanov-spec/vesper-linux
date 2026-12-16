# Vesper uses musl, whose C.UTF-8 locale is always available.
export LANG=${LANG:-C.UTF-8}
export LC_COLLATE=${LC_COLLATE:-C}
