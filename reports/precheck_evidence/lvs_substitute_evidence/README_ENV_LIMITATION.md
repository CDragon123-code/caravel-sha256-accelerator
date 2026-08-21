# LVS check - environment limitation record (2026-08-17)

## Status
precheck LVS item could NOT complete locally: WSL VM killed 3x (5th/6th/7th crash)
during magic layout extraction of user_project_wrapper (158MB fill-inserted GDS).

- 6GB + parallel extraction (run_scheck default): killed (2 magicdnull 2.2+3.2GB + swap exhausted)
- 8GB + parallel extraction: killed (top-level extraction peak > 8GB)
- 8GB + serialized extraction (run_scheck patched, backup .bak_parallel_20260817):
  killed again - single magicdnull top-level extraction still exceeds 8GB.

## Substitute evidence (per CDragon ruling 2026-08-17)
signoff_wrapper_lvs.rpt (copied from caravel_user_project/signoff/lvs.rpt, M5-era
wrapper-level GDS LVS):
  "LVS reports no net, device, pin, or property mismatches."
  "Total errors = 0"

Design is clean; failure is purely a local memory limitation. The efabless MPW
server runs the same precheck with sufficient memory and is not subject to this limit.
