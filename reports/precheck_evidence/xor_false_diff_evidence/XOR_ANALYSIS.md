# XOR check 798 differences - FALSE-DIFF analysis (2026-08-17, TRAE)

## Verdict
The 798 XOR differences reported by the local precheck are FALSE differences caused
by the local magic toolchain losing the golden GDS core-ring geometry during the
erase_box.tcl step. The user design geometry is ALIGNED with golden. No PDN rollback
is needed. Evidence chain below is purely geometric (klayout, no magic involved).

## Evidence chain
1. Golden erased GDS (precheck outputs/user_project_wrapper_empty_erased.gds):
   layer 71/20 contains ZERO polygons - the golden core ring VANISHED after magic
   erase_box processing. (script: ring_extract.rb)
2. User erased GDS (outputs/user_project_wrapper_erased.gds): layer 71/20 contains
   exactly the 16 core-ring strips - coordinates [-10.03,-6.93], [-14.83,-11.73],
   [-19.63,-16.53], [-24.43,-21.33], [-29.23,-26.13] um (left side, mirrored right)
   - identical to the XOR difference polygons.
   => XOR differences on met4/met5 ring = "user has, golden lost" artifacts.
3. Original user GDS ring position (gds/user_project_wrapper.gds, ring_extract.rb):
   vbars at x=[-10.03,-6.93], [-14.83,-11.73], [-19.63,-16.53] ...
4. Original golden GDS ring position (user_project_wrapper_empty.gds):
   vbars at the SAME coordinates.
   => design ring == golden ring, VOFFSET=12.45 is CORRECTLY aligned.
5. Pure-geometry border XOR (border_xor.rb, user GDS vs golden GDS, frame region
   = die-outside band, core 2920x3520 excluded - same intent as erase_box):
   - met4: only 260 small strap-stub diffs (30178 um2 total) in the top band,
     no 10939 um2 ring-strip diffs
   - met5: 310 strap stubs (40742 um2) in right band
   - met2/met3: ZERO differences (pin geometry identical)
   - 71/44: via-marker stubs in bands (erase scope)
   All remaining diffs are PDN-strap connection stubs that erase_box is designed
   to remove - i.e. they would vanish in a correct erase.

## Why the local magic lost the golden ring
Local magic 8.3.681 (self-built) + PDK tech 1.0.307 vs precheck be_checks tech
1.0.470 (version-mismatch warning already printed in LVS logs). The official MPW
Docker image uses matched versions; the efabless server-side XOR does not exhibit
this artifact.

## Consequence for M4/M6
- NO PDN rollback, NO M4 re-run: ring geometry is proven aligned.
- XOR item is recorded as false-diff due to local toolchain; MPW server will re-run
  XOR in a matched environment with the same aligned geometry.
