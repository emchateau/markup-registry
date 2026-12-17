# The markup registry format: rationale and directions

XML applications span a very wide range of domains, yet no directory lists them, and some standards are becoming hard to find. The registry catalogues them to show that XML remains in active use and well suited to many fields, countering claims that it is obsolete. It also identifies abandoned or at-risk projects, so that users can be pointed to archived resources and the international XML organization can organise their transfer and stewardship.

### Audience

The registry will addresses XML users and the wider technical community, with pathways by context of use (AI, minimal computing, low tech…) and learning paths to reach new audiences. It also addresses data consumers: well-established metadata standards and an open data exposure let other projects, from Wikimedia to AI agents, harvest it automatically, which builds its visibility and authority.

## Why a format of our own

The registry describes two kinds of things that no single standard covers well: **standards and languages** ([TEI](https://tei-c.org/), [UBL](https://docs.oasis-open.org/ubl/), [S1000D](https://s1000d.org/)…) and **software** (processors, editors, libraries). Their metadata are best known in two families of standards:

- **[ADMS](https://semiceu.github.io/ADMS/releases/2.00/) and [DCAT](https://www.w3.org/TR/vocab-dcat-3/)**, used by [Interoperable Europe](https://interoperable-europe.ec.europa.eu/) and by data portals, describe semantic assets: schemas, vocabularies, specifications. They say which standard a resource conforms to, which schema language it uses, its versions and its distributions. They say nothing about software.
- **[CodeMeta](https://codemeta.github.io/)**, used by [Software Heritage](https://www.softwareheritage.org/) and in research-software initiatives such as [FAIRCORE4EOSC](https://faircore4eosc.eu/), describes software: repositories, dependencies, programming languages, development status. It has no notion of conformance to a standard or of schema language.

Rather than choosing one and losing half of what we need, we edit records in a single XML format and **generate** both: ADMS 2 / [DCAT-AP](https://semiceu.github.io/DCAT-AP/releases/3.0.1/) RDF for the whole registry, and `codemeta.json` for software. Every element maps to an existing term of these standards; we create no new RDF vocabulary. A detailed comparison of the two models is in the [convergence report](report-codemeta-adms-convergence.md).

The registry is also a showcase of XML technologies at work: a [RELAX NG](https://relaxng.org/) schema guides editors with validation and context-sensitive completion, [XSLT](https://www.w3.org/TR/xslt-30/) turns the same records into [RDF](https://www.w3.org/TR/rdf11-concepts/), [JSON-LD](https://www.w3.org/TR/json-ld11/) and web pages, and [SKOS](https://www.w3.org/TR/skos-reference/) vocabularies are compiled into the schema. Along the way, the format gives ADMS 2 the XML serialisation it lacks.

## How a record is organised

- **Three levels, as in ADMS:** the registry, its resources, and their distributions (files, access points). A schema published in RELAX NG and in [XSD](https://www.w3.org/TR/xmlschema11-1/) is one resource with two distributions.
- **A `@kind` attribute** says what the resource is: `markupLanguage`, `specification`, `software`, `application`, `webApplication`, `webApi`. The CodeMeta software properties are grouped in a `software` element, offered only for software.
- **Simple, memorable names** in lowerCamelCase, taken from [schema.org](https://schema.org/) / CodeMeta when they exist (`name`, `author`, `license`), otherwise from ADMS / DCAT (`conformsTo`, `status`).
- **Controlled vocabularies in SKOS.** Statuses, asset types, interoperability levels and schema languages come from the ADMS vocabularies; development status from [repostatus.org](https://www.repostatus.org/). A record holds a short code (`Completed`, `active`); the exports write the full IRI.
- **A `record` section** describes the record itself: who wrote it, under which licence, and a dated history of changes. This is the starting point for the curation layer below.

The sample record for TEI P5, with its distributions and record history, is about fifty lines of XML.

## Directions

1. **Curation layer.** The registry’s value lies in assessing projects: active, unmaintained, replaced by another, obsolete. These assessments should be dated, attributed to an editor, and kept as a history. The `record` section already records dated changes and their authors; we propose to add explicit assessments (status, successor, recommendation), exported with [PROV-O](https://www.w3.org/TR/prov-o/) and `dcat:CatalogRecord`.
2. **Classification.** The functional classification drafted by the committee will be published as a SKOS vocabulary with its own IRIs, and used through the `theme` element. The [UNESCO Thesaurus](https://vocabularies.unesco.org/), also in SKOS, can index subject domains in the same way; [FORD](https://www.oecd.org/en/about/projects/frascati-manual-development.html) or [TaDiRAH](https://tadirah.info/) could be added for research fields.
3. **Data exposure.** The registry can be published as DCAT-AP (catalogues, Interoperable Europe), as `codemeta.json` (software archives), and later as schema.org JSON-LD embedded in its web pages, which search engines and AI agents read. An [MCP](https://modelcontextprotocol.io/) server could serve the same XML records.
