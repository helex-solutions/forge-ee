### Integration Exchange logical models

Two kinds of layer, with different jobs and deliberately different shapes. The **wire**
models are generated from each registry's own service schema and are what a message is
validated against; the **exchange** and **message** models are hand-authored,
country-neutral, and are what crosses the message bus between a clinical module and IXE —
the message models as entries of a FHIR message `Bundle`. The `wire-common` layer holds only
the extensions the wire models cite.

See `forge-ig/README.md` for how the wire models are regenerated.
