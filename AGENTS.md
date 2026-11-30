# Working on this project

Read [the original charter](research/charter.md), [the current interpretation](README.md) and [the engineering state](research/state.md) before continuing. Preserve the original note as supplied. James welcomes challenges to the framing. Use stock Android as a reference for firmware, board wiring and driver behaviour. Treat application requirements as design decisions. Introduce new machinery when a concrete experiment needs it.

Keep dated observations and their collection conditions in `evidence/`. Keep interpretations and predictions in the experiment notes. Preserve the measurements when a model changes. Identify the software version and hardware variant to which each claim applies.

Prefer the existing Ubuntu WSL 2 distribution. Keep builds on its Linux filesystem. Use USB debugging only with the identified Yoga Book. Collect hardware metadata selectively and keep authentication keys, device serials and personal content out of Git.

James has asked for useful project documentation and research findings to be pushed to `jamtho/essential-behaviour` for periodic review. Check the outgoing changes for private information and for any implementation files or binaries that would be published with them. Other publication requires James's explicit approval.

Get James's explicit approval before rebooting the host, unlocking or rooting the tablet, flashing images, altering partitions, erasing data, running untrusted binaries on the tablet, or doing anything that could damage it or impair recovery. Checkpoint before a host reboot. A change of USB mode calls for fresh identification of the device.
