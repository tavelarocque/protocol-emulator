#!/bin/sh
# Standalone test of sigrok's LIN decoder (libsigrokdecode, as installed)
# with frames built from the LIN 2 specification by gen.py. No chip,
# firmware or injector. Needs python3 and sigrok-cli. Writes the decoder's
# output to out/ with the tool versions in out/versions.json. Exits non-zero
# if any result differs from the expected one.
set -e
here=$(cd "$(dirname "$0")" && pwd)
out="$here/out"
mkdir -p "$out"
python3 "$here/../../../tool_versions.py" "$out/versions.json"
tmp=$(mktemp -d)
python3 -I "$here/gen.py" "$tmp"
for c in clean extra_ff extra_fe extra_00 inserted_ff; do
  sigrok-cli -i "$tmp/$c.vcd" -I vcd -P uart:rx=lin:baudrate=19200,lin \
    -A lin=data:control:error:inline_error,uart=rx-warnings 2>/dev/null > "$out/$c.log"
done
rm -r "$tmp"
for c in clean extra_ff extra_fe extra_00 inserted_ff; do echo "--- $c"; cat "$out/$c.log"; done

bad=0
check() { # check LABEL EXPECTED ACTUAL
  if [ "$2" != "$3" ]; then echo "CHECK FAILED: $1: expected '$2', got '$3'"; bad=1; fi
}
fields() { grep -v -e 'Break condition' -e '^uart-1: Frame error' "$out/$1.log" | sed 's/^lin-1: //' | tr '\n' ',' | sed 's/,$//'; }
errors() { grep -c -e 'Checksum invalid' -e 'P != ' -e 'Sync is not' -e 'lin-1: Error' "$out/$1.log" || true; }
check "clean" "Sync,ID: 23 Parity: 2 (ok),Data: 0x11,Data: 0x22,Data: 0x33,Data: 0x44,Checksum: 0xB1" "$(fields clean)"
check "clean, errors" 0 "$(errors clean)"
check "extra FF taken as the checksum" "Sync,ID: 23 Parity: 2 (ok),Data: 0x11,Data: 0x22,Data: 0x33,Data: 0x44,Data: 0xB1,Checksum: 0xFF" "$(fields extra_ff)"
check "extra FF, errors" 0 "$(errors extra_ff)"
check "extra FE, checksum invalid" 1 "$(grep -c 'Checksum invalid' "$out/extra_fe.log")"
check "inserted FF, five data bytes" "Sync,ID: 23 Parity: 2 (ok),Data: 0x11,Data: 0xFF,Data: 0x22,Data: 0x33,Data: 0x44,Checksum: 0xB1" "$(fields inserted_ff)"
check "inserted FF, errors" 0 "$(errors inserted_ff)"
check "extra 00, the spec's checksum for those five bytes" "Sync,ID: 23 Parity: 2 (ok),Data: 0x11,Data: 0x22,Data: 0x33,Data: 0x44,Data: 0xB1,Checksum: 0x00" "$(fields extra_00)"
check "extra 00, errors" 0 "$(errors extra_00)"
# The break's own frame error, once per case, and no other.
check "UART frame errors, all cases" 5 "$(cat "$out"/*.log | grep -c 'uart-1: Frame error' || true)"
if [ $bad -ne 0 ]; then exit 1; fi
echo
echo "All expected results seen."
