# Essential behaviour and evolving formalisms

James traces this research back over ten years to work on highly interoperable data processing pipelines. The Yoga Book gives us a physical system against which to test ideas that grew out of that work.

The text below preserves the research sections of the original handoff. Read them as a starting position open to revision. Hardware descriptions here reflect what was believed at handoff. The dated project record identifies what has been observed on this particular unit.

## 2. Intellectual background: essential and accidental behaviour

The distinction between essential and accidental complexity in software engineering is well established.

I am interested in a related but distinct distinction: **essential behaviour and accidental behaviour**.

Essential behaviour is behaviour that must exist for a system to satisfy the relevant requirements and constraints.

It might include:

- The mathematically necessary details of an algorithm.
- The exact sequence of communications required to interact with a physical device over a bus.
- The behaviour required by a regulatory or legal regime.
- Timing and latency constraints arising from human perception.
- The preservation of certain information across a power failure.
- The observable consequences of an interaction with a user.

Accidental behaviour comprises the particular machinery through which the essential behaviour is realised, insofar as that machinery is not itself required.

A great deal of the behaviour of conventional software is accidental in this sense. It results from implementation choices, language choices, operating system conventions, architecture, historical decisions, libraries, abstractions and mechanisms for supporting other behaviour.

Accidental does not mean undesirable, wasteful, incorrect or unimportant. Accidental behaviour can be exceptionally well engineered. It can be the best available means of achieving essential behaviour.

The distinction matters because increasingly capable AI engineering agents may make it economically feasible to replace large amounts of implementation rather than maintaining them indefinitely.

If this becomes true, we should reconsider where engineering knowledge resides and what our primary enduring engineering artefacts should be.

## 3. Frames: essential behaviour is contextual

A crucial qualification is that behaviour is essential **with respect to a frame**.

Essentialness is not an intrinsic, context-independent property of behaviour.

A frame can include requirements, assumptions, physical facts, technological constraints, environmental conditions, legal obligations, commitments and decisions already made.

Consider a device for annotating documents using a pen.

Within a very high-level frame, essential behaviour might include sensing the position of a pen and displaying a corresponding annotation with sufficiently low latency.

There is initially no commitment to a particular sensing technology.

We might subsequently investigate the technologies available, their physical properties, their constraints and their relative suitability.

If we choose an electromagnetic digitiser, the frame changes. Certain behaviours associated with that technology may now become essential.

If we commit to using the particular digitiser already present in an existing Lenovo Yoga Book, the frame becomes more specific still.

We now have obligations arising from a particular physical controller, communications protocol, power management mechanism and hardware configuration.

At the lowest level, exact electrical or protocol behaviour may be essential, despite having been entirely irrelevant within the original high-level frame.

Conversely, if we replace the digitiser technology, some previously essential behaviours cease to be essential.

This is not simply conventional decomposition of a high-level specification into lower-level requirements. It involves the evolution of the contextual conditions that determine what is essential.

Frames vary along at least two dimensions:

- Through the lifetime of a project, as knowledge is acquired, assumptions change and decisions are made.
- Across different levels of abstraction, specialisation and implementation.

Frames may overlap, coexist or be incompatible. We may entertain alternative frames while exploring competing designs.

Some commitments are reversible. Others are effectively fixed by the physical or institutional environment in which we are operating.

Do not assume that we already know the correct formal representation of a frame. The development of that representation is itself potentially part of the research.

## 4. Layered formalisms and webs of models

A high-level formalism might describe essential behaviour without committing to its implementation.

To materialise a working system, however, we generally need to specialise that description and introduce additional formalisms that express relevant constraints and behaviours at different levels.

These might include mathematical models, state machines, hardware models, temporal logics, physical models, protocol specifications, information models, interaction models, security models and models of human requirements.

It is tempting to organise these into a hierarchy.

A hierarchy is a useful starting intuition, but the more general structure is a **web of interconnected formalisms**.

The timing requirements of a human interaction model may constrain a hardware power management model. The power management model may constrain a protocol model. The protocol model may expose a limitation that requires us to reconsider the human interaction model.

There may be several models of the same phenomenon, constructed for different purposes.

Different formalisms can expose different properties, relationships and potential errors.

An important research hypothesis is that connections between models make verification substantially more productive.

A model can be internally consistent while contradicting another model of the same system. Those contradictions may reveal errors in our assumptions, implementations, requirements or conceptual understanding.

We should actively seek opportunities to derive verification obligations from relationships between formalisms.

Do not force all knowledge into a single universal ontology or modelling language.

## 5. Formalisms as evolving instruments of thought

The invention of useful mathematical notation is a major intellectual technology.

Good notation does not merely record thought. It makes certain intellectual operations easier, exposes relationships and allows some reasoning to become nearly mechanical.

Humans invent small formalisms routinely, in mathematics, science, engineering and software development.

However, human working memory and the cost of coordinating changes across existing conceptual structures place severe limitations on our ability to invent, revise and migrate complex formalisms.

Consequently, we frequently become constrained by conceptual structures that were established under earlier conditions and that no longer provide the best representation of our understanding.

Large language models appear to possess a particularly interesting capability here.

Given a substantial knowledge graph, an LLM can often infer the conceptual structures and ontologies embodied in it. It can be presented with information that does not fit the existing representation and asked to propose a better representation.

It can attempt to map accumulated knowledge into the new representation, identify information that would be lost, and develop new distinctions.

This suggests the possibility that formalisms themselves could become comparatively inexpensive, fluid engineering artefacts.

Agents could invent them, exchange them, criticise them, specialise them, compose them, discard them and replace them.

We want to investigate this possibility empirically.

The objective is not merely to use AI to write software from formal specifications.

It is to use AI to participate in the ongoing development of the conceptual and formal apparatus through which we understand, specify, verify and ultimately materialise engineering systems.

Our understanding of the problem changes during engineering. The formalisms should be able to change with it.

The correct nomenclature, conceptual distinctions and structures are not necessarily knowable at the beginning of a project.

## 6. RDF and knowledge graphs as a substrate

I am interested in RDF and knowledge graphs as a common representational substrate for this process.

This relates to an existing research interest of mine called DoxaBase.

The idea is to provide enough common apparatus that agents can define, exchange, interpret, manipulate and evolve formalisms.

RDF is attractive because of its flexibility, compositionality, explicit relationships, identifiers and relatively low commitment to a particular conceptual structure.

However, RDF is not necessarily the formalism in which every engineering problem should be expressed directly.

For example, a knowledge graph might represent:

- The structure of a state machine.
- A mathematical equation and its interpretation.
- A temporal constraint.
- A protocol specification.
- An observation from a physical experiment.
- A relationship between two different ontologies.
- A proposed transformation of a formalism.
- The provenance of an engineering claim.

The semantics of those representations may require specialised interpreters, solvers, verification tools or other machinery.

Do not confuse encoding a formalism in RDF with supplying its semantics.

Nor should you confuse RDF syntax validation or SHACL conformance with proof that a representation is correct or corresponds to physical reality.

The graph is a medium for engineering inquiry. It need not pretend to be a single, complete, authoritative model of reality.

It may contain competing interpretations, provisional claims, unresolved questions and alternative conceptualisations, provided these can be distinguished appropriately.

Initially, ordinary RDF files in a Git repository are likely sufficient. We do not yet need a graph database, a distributed agent infrastructure or a comprehensive DoxaBase implementation.

## 7. Ontology evolution and preservation

An important capability we wish to develop is the ability to revise an ontology or formalism while preserving the information that matters.

However, the meaning of preservation cannot simply be assumed.

We might need to preserve original observations, particular logical entailments, answers to relevant queries, behavioural constraints, distinctions between hypotheses, provenance, or the ability to reconstruct an earlier conceptualisation.

Different transformations may have different preservation obligations.

We should develop these obligations in response to actual engineering problems.

An ontology migration that appears persuasive to an LLM is not necessarily semantically valid.

Where appropriate, agents should generate mappings, identify ambiguities, test transformations, search for counterexamples and use deterministic tools to check their work.

Preserve important empirical evidence independently of the ontologies through which it is currently interpreted.

Do not discard observations merely because they are inconvenient for the current conceptual model.

One especially interesting piece of prior art is the institution theory developed by Joseph Goguen and Rod Burstall, concerning abstract logical systems and relationships between formalisms. It may offer relevant ideas concerning preservation of satisfaction under changes of representation.

Investigate it when relevant, but do not make its adoption a prerequisite for practical engineering.

## 8. Adversarial inquiry and verification

We should exploit the ability to obtain multiple independent perspectives from AI agents.

An agent proposing an ontology, model or implementation should not necessarily be the only agent assessing it.

Other agents might be tasked with finding counterexamples, challenging assumptions, proposing alternative conceptual structures, identifying lost information or finding inconsistencies between models.

Whenever appropriate, use classical deterministic approaches alongside LLM reasoning:

- Automated tests.
- Property-based testing.
- Constraint solving.
- Model checking.
- Static analysis.
- Formal verification.
- Measurements on actual hardware.

These approaches are complementary.

Use the least elaborate method sufficient to establish a particular claim, while remaining open to more sophisticated methods when justified.

Distinguish clearly between:

- What we have observed.
- What an existing implementation suggests.
- What a third party claims.
- What we infer.
- What we hypothesise.
- What we require.
- What we have actually verified.

Do not mistake an internally coherent explanation for empirical evidence.

## 9. Materialisation of engineering systems

Conventional software source code fulfils at least two roles.

It instructs machines, but it is also a repository of accumulated engineering knowledge.

The difficulty is that the knowledge of essential behaviour is often deeply entangled with accidental implementation behaviour.

Historically, separately extracting, formalising and maintaining that knowledge has been prohibitively expensive.

Increasingly capable AI agents may change that calculation.

I am interested in a future in which the accumulated understanding of an engineering problem can be maintained more independently from its particular materialisation.

The implementation could then be regenerated, replaced or specialised for a new frame.

This does not mean that we should discard existing software engineering knowledge, rewrite every library, or regenerate everything on every change.

Existing source code, mature components and conventional engineering practices are valuable resources.

The question is whether a different separation of responsibilities becomes viable as engineering costs change.

One eventual experimental test would be to give a fresh agent or group of agents access to our accumulated knowledge, models, evidence and verification apparatus, without giving them access to the particular implementation we have produced.

Could they materialise an alternative implementation that preserves the relevant essential behaviour?

This would provide evidence about the adequacy of our representation of engineering knowledge.

It would not prove that we had captured every conceivable essential behaviour. The experiment is necessarily relative to the specified frames, requirements and verification apparatus.

## 10. The physical experimental subject

The immediate practical project concerns an original Lenovo Yoga Book running an old version of Android.

The device has an Intel Atom processor and unusual hardware, including a lower panel combining an illuminated Halo keyboard with a Wacom electromagnetic digitiser.

The display itself has a different capacitive input technology. Do not assume that the high-quality electromagnetic digitiser is physically present beneath the LCD.

The original Android and Windows variants may differ in their firmware, boot environments and hardware configuration.

We need to identify the precise device and verify its properties rather than relying on assumptions.

There are two related practical ambitions.

First, we want to recover engineering control over the hardware of an abandoned consumer device.

Second, we may construct a specialised computing environment for human–agent collaboration, particularly for reviewing and annotating agent-generated documents and plans.

In principle, the device could become a dedicated terminal for communicating with AI agents, with local pen input and display functionality and substantial processing performed remotely.

However, this application is not an irrevocable commitment. The main research project is the engineering methodology.

## 11. Unikernels and specialised operating systems

I am interested in investigating whether AI engineering changes the value proposition of conventional general-purpose operating systems.

Unikernels, library operating systems and application-specific bootable systems are particularly interesting.

As software becomes cheaper to materialise, it may become increasingly practical to construct specialised systems closely fitted to a particular application and hardware platform.

Rather than deploying an application onto a separately maintained general-purpose operating system, we might materialise much of the software stack as a single specialised system.

We may retain bootloaders, reusable libraries, existing drivers, verified components and other separately maintained elements wherever appropriate.

Do not get distracted by whether a particular design meets a purist definition of a unikernel.

Equally, do not prematurely conclude that a unikernel is the optimal engineering solution.

We want to investigate the hypothesis, not manufacture evidence in its favour.

A conventional Linux installation might be a valuable reference system, experimental instrument or intermediate step. It need not be the final architecture.

Potentially relevant projects include Unikernel Linux (UKL), Unikraft and other library operating system approaches.

Investigate the actual feasibility of reusing mature Linux drivers and other existing work on the Yoga Book.

We are not conducting an exercise in unnecessarily rewriting existing software from scratch.

## 12. Research philosophy: begin simply

The preceding background is deliberately extensive because I want you to understand the intellectual ambitions and avoid interpreting this as an ordinary hardware porting project.

However, it does not follow that we should begin by building a large theoretical framework.

Quite the opposite.

**Start as simply as is reasonable.**

Let actual problems motivate the introduction of new abstractions, formalisms, ontologies and infrastructure.

Do not begin by designing an exhaustive meta-ontology of engineering, frames, behaviour or knowledge.

Do not construct an elaborate multi-agent orchestration system before we have established communication with the physical device.

Do not turn these methodological ideas into a rigid set of processes that every experiment must satisfy.

We should be willing to produce simple, provisional representations and then encounter their limitations.

The evolution of these representations is itself part of the research.

I want you to challenge my ideas where appropriate. Treat them as research hypotheses and directions for exploration, not doctrines to which evidence must conform.
