# Steam repair plan

## Evidence through 2026-12-26

The launcher environment fixes are installed in `linux-steam-utils-20260923`.
They scope the Linux preload and library variables to the client, clear Scout
runtime variables before the web helper, preserve the host D-Bus session, and
select the active SteamRT platform.

`steam -cef-disable-gpu` on the real display reaches CEF 126.0.0.3188. The
remaining failure is the 64-bit web helper's IPC exchange with the 32-bit
client. The first confirmed calls are `IClientUtils::0xf90fd242`,
`GetSteamRealm` with failure code 12, `IClientUtils::0xab7236c0`, and
`GetInstallPath` with failure code 12. The helper then exits on SIGSEGV.

Xephyr on display `:11` provides GLX and RANDR. Steam reaches CEF there too.
The software-GL variant produces the same IPC failures. Xephyr reports an
initial `glXCreateContext failed`, but that is followed by CEF startup and is
not the first fatal event. Xnest lacks GLX and is unsuitable for this test.

## Next focused work

1. Capture the exact Steam client and web-helper `steamclient.so` mappings and
   symbol versions in the same run.
2. Compare the IPC interface tables and exported `SteamClient023` entry points
   between `ubuntu12_32/steamclient.so` and `steamrt64/steamclient.so`.
3. Test the helper against the matching 64-bit client launch path, keeping the
   existing Linuxulator environment fixes unchanged.
4. If the interface mismatch is confirmed, route the helper to the compatible
   client library or add a narrow compatibility translation for only the two
   observed calls. Do not change Vulkan handling as part of this work.
5. Rebuild and install the package, then verify CEF startup, IPC calls, process
   exit state, and visible X windows on both the real display and Xephyr.

## Retained evidence

- `/tmp/steam-nogpu-normal-00nNJX3D`
- `/tmp/steam-xephyr-nogpu-JcRvo8Ml`
- `/tmp/steam-xephyr-swgl-iU0HRZ9H`
