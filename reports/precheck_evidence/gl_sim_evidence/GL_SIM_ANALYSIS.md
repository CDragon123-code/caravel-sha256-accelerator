# GL (Gate-Level) Post-Synthesis Simulation - CRITICAL FINDING (2026-08-17 21:35, TRAE)

## Verdict
**RTL functional simulation PASSES, GL simulation DEADLOCKS.** The SHA-256 core
contains control/datapath registers with NO reset coverage. On real silicon these
registers power up in random states and the hash engine locks up. Repeated
trigger retries (8x) CANNOT recover - firmware mitigation is disproven.

## Evidence chain

### 1. RTL sim: ALL TESTS PASSED
Command: iverilog tb_user_proj_example.v user_proj_example.v SHA256.v (-I .)
Output (verbatim):
```
[1598000]   EOC received after 32 polls
[1628000]   H[0] = 0xba7816bf (expected 0xba7816bf)       OK
... (H[1]..H[7] all OK)
=== ALL TESTS PASSED ===
```
Test vector: SHA-256("abc") - algorithm and wbs protocol are functionally correct.

### 2. GL sim: eoc=x deadlock, 9 errors
DUT: verilog/gl/user_proj_example.v (m3_run16 final GL netlist)
Models: sky130_fd_sc_hd.v + primitives.v, -DUSE_POWER_PINS -DFUNCTIONAL
Tried both zero-delay and -DUNIT_DELAY=#1 -> identical failure:
```
[578000]   status = 0xX0000000 (eoc=x, busy=0, wr_ptr=0)
[6608000]   ERROR: EOC never received!
[6638000]   H[0] = 0xxX000000 (expected 0xba7816bf) MISMATCH
... (H[1]..H[7] all MISMATCH)
=== 9 ERRORS ===
```
Note: busy=0, wr_ptr=0 are deterministic -> the RESETTED domain works; only the
UNRESETTED domain is x.

### 3. Retry probe: 8 triggers all fail (firmware mitigation disproven)
tb_gl_retry.v: write msg -> (trigger + wait 600 cycles + poll) x8:
```
attempt 0..7: status=0xX0000000 eoc=x
=== RETRY SIM: DEADLOCK - 8 TRIGGERS ALL FAILED (x not recoverable) ===
```

### 4. Structural root cause (RTL source inspection)
- counter.v (SHA-256 main control FSM, Q0..Q6, generates addr/eoc):
  `always @(posedge clk) Q0<=dQ0; ...` - **NO reset branch at all**.
- expansion.v (message schedule W array, 16x32=512 FFs): `always @(posedge clk)`
  with no reset.
- compression.v (working vars a..h): HAS rst + IV load (correct).
- user_proj_example.v (wbs interface FSM): has reset (busy/wr_ptr prove it).
- GL netlist DFF census: dfxtp (no reset) = 1575, dfrtp (reset) = 51
  -> **96.9% of flip-flops power up undefined**.

## Silicon risk
On sky130, dfxtp powers up in an unpredictable state. The hash control FSM
(counter.v) can power up in an illegal/locked state; since x-dominant logic in
4-state sim never resolves and retry cannot unlock, the SHA-256 accelerator is
UNRELIABLE on first power-up. Probability of a working hash on any given boot
is low. This is a REAL functional silicon risk, not a sim artifact (models are
functional, delays are not a factor - failure identical at 0-delay and #1-delay).

## Options for CDragon
A. RTL fix + full re-run: add synchronous reset to counter.v (Q0..Q6) and
   expansion.v (W array), re-run synthesis -> floorplan -> ... -> full signoff
   (M3-M6 redo). Highest cost, zero residual risk.
B. Submit with known limitation: physical signoff is 100% clean (DRC 0 / LVS 0 /
   STA met / OEB PASS); record GL deadlock as known-issue. MPW precheck does not
   run GL sim - no submission blocker. Risk: chip hashes unreliably.
C. Hybrid: submit current GDS for MPW slot AND start RTL-fix re-run in parallel;
   replace GDS before shuttle close if re-run completes (if rules allow tag move).

## Reproduction
All files in this directory:
- tb_user_proj_example_gl.v (GL tb, auto-derived from RTL tb)
- tb_gl_retry.v (retry probe)
- gl_sim_fail.log / gl_sim_zerodelay_fail.log (GL sim outputs)
Rebuild: iverilog -g2012 -DUSE_POWER_PINS -DFUNCTIONAL -DUNIT_DELAY=#1 \
  tb_user_proj_example_gl.v ../gl/user_proj_example.v \
  $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/verilog/{sky130_fd_sc_hd.v,primitives.v}
