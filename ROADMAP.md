# Roadmap

Planned work, by milestone. The open decisions are discussed in section 8 of the
[report](docs/report-codemeta-adms-convergence.xhtml).

## 0.1.0 — leave beta

- Decide the XML namespace of the format (now the provisional `urn:markup-registry`).
- Give the registry vocabulary a base IRI: resource kinds, and the schema languages
  missing from ADMS (ODD, NVDL, XSLT, XProc), so that `kind` is exported as `dct:type`.
- Decide the version granularity: one record per version, per work, or both.
- Choose a licence.
- Automate the tests: schema validation, export comparison, DCAT-AP SHACL validation.

## Next
- A curation layer for the ioxml-registry
- A functionnal vocabulary for classification
- Unesco thesaurus for classification 
- A role vocabulary to export editor, producer, funder, sponsor and the relations
  between software to DCAT.
- Coverage gaps: structured identifiers (scheme, version, agency IRI), ADMS 1 publisher
  and licence types, geographic and temporal coverage, looser CodeMeta values.

## Later

- A schema.org JSON-LD export to embed in the registry’s web pages.
- Schematron rules for what the grammar cannot check.
- An oXygen framework: new-record templates, Schematron Quick Fixes.
- The CodeMeta ↔ DCAT crosswalk as SSSOM.

