# ConnectWise Control cutover drill (Ninja-down)

Goal: prove a tech can start remote support **without NinjaOne**, using eRemote
Server Pro + the eRemote client.

## Prerequisites

- [ ] Pro server running with license applied
- [ ] At least 3 enrolled endpoints visible in Pro console (name + group)
- [ ] Tech accounts created (not shared admin)
- [ ] Tech workstation has eRemote client pointed at Pro (ID + key + API)
- [ ] ConnectWise Control still available as fallback during the drill

## Drill steps

1. **Freeze Ninja for the drill** — do not use Ninja device tools, scripts, or
   `Launch-eRemote.ps1`. Treat Ninja as unavailable.
2. Open Pro console: `https://<eremote-host>/` (or `http://<ip>:21114`).
3. Search for a known client device by hostname / tag.
4. Start a remote desktop session from the console (or from eRemote address book
   logged into the same Pro account).
5. Verify clipboard / basic input; disconnect cleanly.
6. Repeat for a second org/device if multi-tenant groups are in use.

## Pass criteria

- Session starts in under a few minutes without any Ninja UI
- Device was findable by name (not only raw ID)
- Second tech can perform the same steps with their own login

## After a passing drill

1. Keep Control until enrollment coverage is acceptable across the fleet.
2. Schedule Control backup retirement; document Pro console URL in the internal
   runbook.
3. Keep Ninja install/configure scripts for mass deploy when Ninja is healthy.

## Fail / rollback

If Pro console or signaling fails, fall back to ConnectWise Control and open an
incident on the eRemote Server host (containers, ports 21114–21119, license).
