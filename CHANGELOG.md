# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Roadmap (`ROADMAP.md`).
- Rationale of the format and its directions, for the IOXML Outreach and Activity
  Committee (`docs/format-rationale.xhtml`).
- Documentation site built with XSLT (`xslt/site/`): the documents, a schema reference
  generated from the RELAX NG schema, the sample records with their exports, and the
  crosswalk, styled with modules of the Template CSS library (`xslt/site/css/`). A GitHub
  Actions workflow validates the samples and publishes the site on GitHub Pages.
- Light and dark theme toggle in the site menu, which remembers the reader’s choice.

### Changed

- The documentation in `docs/` is written in XHTML 5 instead of Markdown.

## [0.1.0-beta.1] - 2026-12-17

### Added

- ADMS 1.01 XML Schema (`schemas/ADMS_XML_Schema_v1.01/`).
- Sample ADMS record for TEI P5 (`samples/tei-p5.adms.xml`).
- RELAX NG schema to edit CodeMeta 4.0 records in XML
  (`schemas/codemeta-4.0/codemeta.rng`).
- `xml:lang` language tags (inherited, converted to `@language`) on the
  natural-language text properties of CodeMeta records.
- `type` attribute to declare several types on a CodeMeta node (`"@type"` becomes
  an array), with a Schematron warning on repeated types.
- Additional Schematron rules (`schemas/codemeta-4.0/codemeta.sch`).
- XSLT 3.0 conversion of a CodeMeta XML record to `codemeta.json`
  (`xslt/codemeta2json.xsl`).
- Crosswalk between CodeMeta 4.0, ADMS 2, DCAT 3, DCAT-AP 3.0.1 and ADMS 1.01 XML
  (`docs/crosswalk-codemeta-adms.csv`).
- Report on the convergence of the models, with the strategy for the registry XML
  format and a description of its implementation: record structure, controlled
  vocabularies, export rules and open decisions
  (`docs/report-codemeta-adms-convergence.md`).
- Sample CodeMeta record for the TEI XSLT Stylesheets
  (`samples/tei-stylesheets.codemeta.xml`).
- RELAX NG schema of the registry editing format, common to ADMS and CodeMeta records,
  with the CodeMeta and DCAT mapping of each element in its annotations
  (`schemas/registry/registry.rng`).
- Sample records in this format for TEI P5 and the TEI XSLT Stylesheets
  (`samples/tei-p5.registry.xml`, `samples/tei-stylesheets.registry.xml`).
- ADMS 1.0 controlled vocabularies in SKOS, through the Git submodule
  `vocabularies/ADMS-AP` (repository SEMICeu/ADMS-AP, file `purl.org/ADMS_SKOS_v1.00.rdf`),
  and an XSLT conversion of a SKOS file to a RELAX NG module (`xslt/skos2rng.xsl`),
  which generates the `assetType`, `status`, `interoperabilityLevel` and
  `representationTechnique` value lists of the schema
  (`schemas/registry/adms-vocabularies.rng`).
- XSLT exports of registry records to `codemeta.json` (`xslt/registry2codemeta.xsl`)
  and to ADMS 2 / DCAT-AP 3.0.1 RDF/XML (`xslt/registry2dcat.xsl`).
- Repository documentation (`README.md`).

### Changed

- schema.org terms are prefixed with `sdo:` (instead of `schema:`) in the crosswalk
  and the report (`docs/`), which now declares the prefixes it uses.

### Fixed

- ADMS status: the ADMS 1.0 code list is not mandated by ADMS 2; DCAT-AP 3.0.1
  requires the EU Distribution Status vocabulary on distributions (`docs/`).

[Unreleased]: https://github.com/emchateau/markup-registry/compare/v0.1.0-beta.1...HEAD
[0.1.0-beta.1]: https://github.com/emchateau/markup-registry/releases/tag/v0.1.0-beta.1
