# Release security gate

This gate applies before every GitHub release upload or RecompLauncher submission. A package build, a local antivirus result, and an old scan are not substitutes for a current VirusTotal report on the exact artifact.

## Required checks

1. Build the final ZIP and record version, source commit, size, and SHA-256.
2. Extract that exact ZIP into a clean directory. Run the package verifier and compare the extracted file list with the declared manifest.
3. Scan the extracted directory with Microsoft Defender using current signatures. Record the signature version, timestamp, path, and result. A compressed ZIP may be skipped by Defender; record that explicitly and rely on the extracted scan for local coverage.
4. Check the ZIP's exact SHA-256 on VirusTotal. If no report exists, submit that ZIP and verify that the resulting report shows zero detections before release. Check the packaged executable separately if it has its own file hash. Record each report URL, analysis time, vendor count, and detection count.
5. Any detection blocks distribution. Investigate the cause, correct it or obtain vendor reclassification, then build and scan the exact final artifact again. A generic or ML label alone is not proof of a false positive.
6. Before uploading to GitHub or sending the RecompLauncher submission, compare the uploaded asset's SHA-256 with the tested ZIP.
7. If a published artifact is later reported, update the project status promptly, pause further promotion, and make a replacement only after the new artifact passes this gate.

VirusTotal uploads are shared with its security community. The person submitting the file must review the service's terms and sharing notice before upload.

## Current evidence — 2026-12-29

| Artifact | SHA-256 | VirusTotal | Microsoft Defender |
| --- | --- | --- | --- |
| `CPOR-v0.1.0-alpha.1-Windows-x64.zip` | `b1502cb700cafb448e30213bebdb7d42eb5945314ef6a9a20523fd864ae83a03` | 3/66 flagged: Google `Detected`, Tamiza `ML:MSIL/Generic.T5`, Varist `W32/MSIL_Agent.GX.gen!Eldorado` | Not rescanned in this task |
| `CPOR-v0.1.0-alpha.2-Windows-x64.zip` | `7cb7a531ddd8e281b05fb1a75b3585b1c70ed6bc3437849e8b2c21bec013e3d7` | 2/67 flagged: Google `Detected`, Varist `W32/MSIL_Agent.GX.gen!Eldorado` | Not rescanned in this task |
| Current alpha3 security candidate ZIP, not published | See the local verification record for the exact candidate SHA-256 | Not submitted; upload awaits the user's confirmation because VirusTotal shares submissions with its community | Extracted candidate package scanned with signatures `1.469.17.0` (2026-12-28 21:34 UTC), no threats. Defender skipped the compressed ZIP.

Both published prereleases fail the current VirusTotal zero-detection gate. The alpha3 candidate is not approved for release because its VirusTotal result is missing. Do not describe it as clean or submit it to RecompLauncher until that report is available and has zero detections.

The candidate removes `-ExecutionPolicy Bypass` from the bootstrapper and the package verifier now rejects that option in source or the compiled PE. The local regression check rejects the old alpha2 package and accepts the corrected candidate. This change addresses a concrete heuristic trigger, but does not by itself prove the VirusTotal classification will change.

### Submission record template

```text
Version / source commit:
ZIP filename / size / SHA-256:
Extracted manifest and verifier result:
Defender product / signatures / timestamp / ZIP result / extracted-folder result:
VirusTotal ZIP report URL / analysis time / vendors / detections:
VirusTotal executable report URL / analysis time / vendors / detections:
Uploaded GitHub asset SHA-256 equals tested ZIP:
Decision: PASS / BLOCKED
```

### Resumo PT-BR

Os dois ZIPs publicados têm alertas atuais no VirusTotal. O candidato corrigido passou no scan Defender da pasta extraída, mas o ZIP foi ignorado pelo Defender e ainda não foi enviado ao VirusTotal. Ele continua bloqueado para release e catálogo até haver relatório do hash exato com zero detecções.
