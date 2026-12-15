#!/bin/zsh
# usage: judge3.sh B <name>
P=$1; N=$2; R=/Users/tavelarocque/CODE/protocol-emulator; K=$HOME/census3-kits/$N; D=$R/flex/census3/$P/$N
S=/private/tmp/claude-501/-Users-tavelarocque-CODE-protocol-emulator/a850d928-afb6-4181-9335-4ac9e39ae6d8/scratchpad
ls -la -D '%Y-%m-%dT%H:%M:%S' $K
echo "-- hashes (expect isa 7b73f596, pe_sim 2897858c, TASK per TASK-hashes3.txt)"
shasum -a 256 $K/TASK.md $K/isa.md $K/pe_sim | cut -c1-16
grep " $N/TASK.md" $R/flex/census3/TASK-hashes3.txt | cut -c1-16
echo "-- run_args"; cat $K/run_args.txt
J=$S/judge-$N; rm -rf $J; mkdir -p $J
cp $K/*.s $K/run_args.txt $K/notes.md $K/pe_sim $J/
mkdir -p $D/handin $D/judged; cp $K/*.s $K/run_args.txt $K/notes.md $D/handin/; cp $K/TASK.md $D/TASK.md
cd $S
for s in 1 2 3 4 5; do echo "== seed $s"; python3 $D/hidden/accept.py $J $s 2>&1; done > $D/judged/accept_seeds1-5.txt
grep -c "ACCEPT PASS" $D/judged/accept_seeds1-5.txt
grep -E "^== seed|ACCEPT" $D/judged/accept_seeds1-5.txt
echo "-- length"; (cd $K && for f in *.s; do echo "$f $(./pe_sim asm $f | wc -l)"; done)
