# Essential behaviour

James began this research more than ten years ago with a question about highly interoperable data processing pipelines. The present question is broader. **What engineering knowledge would we need to preserve for someone else to build a different working implementation, even after the concepts we use to describe the system have changed?**

The **[original project note](research/charter.md)** is the starting point for review. It preserves all eighteen sections of the initial handoff as supplied, including the intellectual background, the proposed experiments and the original commissioning instructions. The account below is a working interpretation, open to correction.

## The research hypothesis

Behaviour is essential relative to a *frame*: the requirements, physical facts and commitments that apply to a particular engineering question. An annotation system might need to capture pen position with acceptable latency. Choosing the digitiser already fitted to a Yoga Book adds obligations involving a particular controller and its wiring. Choosing a Linux kernel might allow an existing driver to discharge some of those obligations for us. Replacing the digitiser, retaining its firmware or changing the power budget can each change what the implementation must do. An accidental behaviour can still be an excellent engineering choice.

Much of this knowledge lives in code. A driver may contain a pause that took someone weeks of bench work to discover. Reading the constant alone tells a future engineer little about which failure it prevents, the conditions under which it applies or how much margin it includes. The hypothesis is that agents could make it economical to recover and maintain that understanding separately enough to use it again.

Can agents make inventing and revising formalisms an ordinary part of engineering? In our driver comparison, one implementation holds reset asserted during recovery; another waits after releasing reset during power-up. A single “reset delay” field loses the distinction. Describing each interval by its starting event, ending event and operating condition makes it possible to ask which one constrains the first successful transaction. As our understanding changes, an agent might propose a better vocabulary, translate existing claims and check which observations, distinctions or answers survive. DoxaBase and RDF are candidates for connecting such models and recording their provenance. Each formalism still needs an interpretation and a way to test its claims. [Reset comparison](experiments/panel.md)

An eventual test is to give a fresh agent the accumulated evidence, models and checks, withhold our implementation, and see whether it can materialise another one that meets the chosen requirements. Where it fails, we should learn something specific about what our record omitted.

## Why this tablet?

The Android Lenovo Yoga Book YB1-X90F gives us a working specimen with a pen digitiser and a capacitive Halo keyboard in its lower panel. We want enough control over that hardware to consider a specialised system, possibly one using Linux drivers in a unikernel. Stock Android is an instrument for reverse engineering. A behaviour seen in a stock app becomes a requirement for a future application only if we choose it for that application.

On this unit we have identified the two I²C clients and the drivers bound to them. A public Linux board description identifies the same controller addresses and specifies a 150 ms delay after releasing the digitiser reset. How much delay does the physical controller need before it can answer? Which existing driver already handles that for us? These questions give the general idea an engineering consequence. [Device evidence](evidence/2026-11-30-panel-bindings.md) · [Driver comparison and open questions](experiments/panel.md)

The first physical milestone is to boot Linux and return to Android. This X90F uses 64-bit EFI. We reached its Android bootloader menu and verified the return to the original Android build over USB. The screen reported Secure Boot enabled and the bootloader locked. The enrolled keys remain unknown. In a VM, Lubuntu 24.04.5 reached a live desktop with Microsoft's keys enrolled. With keys from an older X90F factory package the VM refused Lubuntu and Debian and accepted Lenovo's loader. Lenovo's manual recovery lookup returned no match, and the older package's “update” profile formats user data. [Physical visit and recovery findings](evidence/2026-12-01-x90f-recovery-compatibility.md#observed-on-the-physical-x90f-during-the-attended-visit) · [Firmware experiment](evidence/2026-12-01-firmware-trust-and-pen.md) · [Route estimates](research/os-routes.md)

The next milestone is a real pen stroke under Linux. The same Lubuntu image includes the lower-panel switch, Wacom input and board drivers. A separately built Ubuntu diagnostic also reached userspace in QEMU and can check for a pen contact with in-range coordinates and nonzero pressure. [Workstation probe and build record](implementations/linux-probe/README.md)

The [engineering notebook](research/state.md) records the working USB connection and where to resume. The [original charter](research/charter.md) gives the fuller argument for evolving formalisms, verification across models and materialising systems from engineering knowledge.
