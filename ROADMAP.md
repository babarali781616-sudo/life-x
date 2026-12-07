# Roadmap

1. **Close the Phase 08 checkpoint.** Review the current changes, run the documented portable suites, finish the Phase 08 report and source archive, check changed files and recovery archive. Keep the progress note accurate.
2. **Build on Intel macOS 13.** Open `NativeRehearsal/ClassPilotPro/ClassPilotPro.xcodeproj` or run `Build-Rehearsal.command` on the Mac. Fix actual compiler diagnostics without silently raising minimum macOS or changing storage identity.
3. **Run isolated Mac acceptance.** Make verified private copies of original stores, stage them with the supplied tool, run the rehearsal app against staging, check file pickers, themes, notifications, backup/restore and existing module workflows.
4. **Complete the remaining feature work.** Use the original user briefs and `FEATURE_STATUS.md`. Do not invent missing requirements. Resolve data ownership and links, accessibility, failure recovery and regressions.
5. **Validate production migration design.** Inspect installed app identities, schemas, preferences, attachments and actual data on the Mac. Compare stable IDs, relationships, counts and totals. Design and test a reversible migration on copies. Obtain approval before replacing any production data.
6. **Prepare distribution.** After feature and data gates pass, build x86_64, test install/update/rollback and sign/notarize according to the chosen distribution channel. Generate and verify the final DMG only for the final milestone requested by the owner.

Keep changes small, preserve historical phase checkpoints, and add verification evidence to the milestone report.
