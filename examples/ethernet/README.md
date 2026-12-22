# 10 Mbit Ethernet, sent and received

One of the competition's stretch goals, as two programs. Both need a 40 MHz
clock: a bit is four clocks. They are generated from
[`model/firmware.ml`](../../model/firmware.ml), like the files one folder up.

| File | What it does | Instructions |
|---|---|---|
| [`eth_tx.s`](eth_tx.s) | Sends a frame from the packet buffer: preamble, Manchester code, CRC-32 and the idle signal, then a link pulse every 16 ms | 70 |
| [`eth_rx.s`](eth_rx.s) | Receives a frame through the bit sampler, which recovers the sender's clock, into the packet buffer, with its length and CRC | 14 |

The host's side is `EthernetTx` and `EthernetRx` in
[`host/more_protocols.py`](../../host/more_protocols.py); the pins, registers
and parts on the board are in the [datasheet](../../docs/info.md).

`pe_sim asm examples/ethernet/eth_rx.s` assembles the receiver. The
transmitter's first word goes at address 51, so that its bit loops fall in
one page, and `pe_sim` starts at 0, so use its image,
[`test/eth_tx.hex`](../../test/eth_tx.hex).

To run both on the chip's RTL, against a receiver and a sender written from
IEEE 802.3 for this project:

```
cd test && make COCOTB_TESTCASE=test_ethernet,test_ethernet_receive
```

What it does not do: at 40 MHz the receiver takes edges up to 6 ns from
their place, and the standard asks for 13.5 ns, so it needs a clean, short
link. The packet buffer holds one direction at a time.
