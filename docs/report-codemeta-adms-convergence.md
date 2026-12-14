# CodeMeta and ADMS: model convergence for the XML standards and tools registry

*Analysis and proposal — December 2026*

## Summary

The registry must describe several types of resources, such as computing standards, standards and specifications that use the XML format, as well as software and applications. The CodeMeta and ADMS metadata models appear relevant for describing these resources.

- **CodeMeta 4.0** is a schema.org-based vocabulary dedicated to software, published as JSON-LD (`codemeta.json`);
- **ADMS 2.00** is a minimal vocabulary for “semantic assets” (schemas, code lists, ontologies…), designed to be used inside a DCAT profile and published as RDF.

Comparing the two formats leads to the following observations:

1. **The descriptive core converges well.** Of the 78 CodeMeta properties, 32 have an exact or close equivalent in ADMS 2 / DCAT 3, mostly through Dublin Core terms (`title`, `description`, `dates`, `keywords`, `licence`, `publisher`, `creator`, `version`).
2. **The structures differ.** CodeMeta describes a piece of software on a single node. ADMS and DCAT separate the asset (the work) from its distributions (the files or access points) and from the repository that catalogues them. Download URLs, file formats and licences move to the distribution level.
3. **The models offer complementary coverage.** CodeMeta has no way to state the standard a resource conforms to, the schema language it is expressed in, its language, a structured identifier or version links. These are exactly what an XML standards registry needs. DCAT and ADMS have nothing for software: source repositories, dependencies, runtime requirements, programming languages.
4. **Typing differs.** CodeMeta types a resource by its RDF class (`@type`), which determines the expected properties. ADMS types it by a value from a controlled vocabulary (`dct:type`) and keeps one common structure for every kind of asset.

**Proposal:** define an XML editing format for the whole registry, built on the layered ADMS/DCAT structure (registry, resource, distributions), with a generic resource record whose kind is drawn from a controlled vocabulary. The software-specific properties of CodeMeta form a module, used only for software resources. Two exports are generated from the XML: `codemeta.json` for software resources, and DCAT-AP-compatible RDF for the whole registry. No new RDF vocabulary is created: the XML layer is mapped term by term onto existing vocabularies.

The complete term-by-term mapping can be find in [`crosswalk-codemeta-adms.csv`](crosswalk-codemeta-adms.csv).

## 1. Scope and sources

| Specification | Version used | Status |
|---|---|---|
| CodeMeta | 4.0, released 29 September 2026 (context `https://w3id.org/codemeta/4.0`) | Current release |
| ADMS | 2.00, released 21 June 2023 by SEMIC; a later draft adds guidance on `adms:Identifier` | Current release |
| DCAT | 3, W3C Recommendation of 22 August 2024 | Current release |
| DCAT-AP | 3.0.1, released 4 June 2026 | Current release |
| ADMS XML Schema | 1.01 (UBL-based, implementing ADMS 1.00), 30 May 2012 | For reference |
| ADMS controlled vocabularies | ADMS SKOS 1.00 (`http://purl.org/adms/…`) | Used in the ADMS 2 examples, not mandated by the specification |

The analysis relies on the published files: CodeMeta context and definitions (`codemeta.jsonld`, `codemeta_all.jsonld`), the official CodeMeta → DCAT 3 crosswalk, the ADMS 2 vocabulary (`adms.ttl`) and specification, the DCAT 3 Recommendation and the DCAT-AP 3.0.1 SHACL shapes.

This report and the crosswalk use the following prefixes:

| Prefix | Namespace | Vocabulary |
|---|---|---|
| `sdo:` | `https://schema.org/` | schema.org |
| `codemeta:` | `https://w3id.org/codemeta/terms/` | CodeMeta-specific terms |
| `adms:` | `http://www.w3.org/ns/adms#` | ADMS |
| `dcat:` | `http://www.w3.org/ns/dcat#` | DCAT |
| `dct:`, `dcterms:` | `http://purl.org/dc/terms/` | Dublin Core terms (`dcterms:` only where the official CodeMeta crosswalk is quoted) |
| `foaf:` | `http://xmlns.com/foaf/0.1/` | FOAF |
| `vcard:` | `http://www.w3.org/2006/vcard/ns#` | vCard |
| `prov:` | `http://www.w3.org/ns/prov#` | PROV-O |
| `skos:` | `http://www.w3.org/2004/02/skos/core#` | SKOS |
| `owl:` | `http://www.w3.org/2002/07/owl#` | OWL |
| `org:` | `http://www.w3.org/ns/org#` | Organization ontology |
| `locn:` | `http://www.w3.org/ns/locn#` | ISA Core Location |
| `spdx:` | `http://spdx.org/rdf/terms#` | SPDX |
| `doap:` | `http://usefulinc.com/ns/doap#` | DOAP |
| `bibo:` | `http://purl.org/ontology/bibo/` | Bibliographic Ontology |
| `frapo:` | `http://purl.org/cerif/frapo/` | Funding, Research Administration and Projects Ontology |

The `adms_1_xml` column of the crosswalk uses the XML namespaces of the ADMS 1.01 XML Schema: `cva:` (`http://www.w3.org/ns/adms/AggregateComponents`), `cvb:` (`http://www.w3.org/ns/adms/BasicComponents`), `cac:` (`urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2`) and `cbc:` (`urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2`).

## 2. The two models

### CodeMeta 4.0

- A vocabulary for describing **one piece of software**, built on schema.org (`sdo:SoftwareSourceCode`, `sdo:SoftwareApplication`) plus thirteen CodeMeta-specific terms (`codemeta:` namespace: `issueTracker`, `readme`, `developmentStatus`, `continuousIntegration`…).
- **Flat structure:** every property sits on the software node. Agents (`sdo:Person`, `sdo:Organization`), roles (`sdo:Role`), grants and languages are nested nodes.
- **Typing by class:** `@type` is an RDF class, and the class determines which properties apply.
- **Author order is significant:** `sdo:author` and `sdo:contributor` are ordered JSON-LD lists.
- Published as JSON-LD; the context is the reference for valid terms. A term missing from the context is dropped when the document is expanded.

### ADMS 2.00

- A **minimal vocabulary**: four classes (`Asset`, `AssetDistribution`, `AssetRepository`, `Identifier`) and thirteen properties (`status`, `representationTechnique`, `interoperabilityLevel`, `versionNotes`, `identifier`, `sample`, `translation`, `includedAsset`, `prev`, `next`, `last`, `supportedSchema`, `schemaAgency`).
- **Decoupled from DCAT since version 2**, but the specification recommends building a DCAT profile that includes the ADMS terms. In such a profile, `AssetRepository`, `Asset` and `AssetDistribution` correspond to `dcat:Catalog`, `dcat:Dataset` and `dcat:Distribution`. Titles, descriptions, dates and licences come from DCAT and Dublin Core.
- **Three levels, after FRBR:** the asset is the work and its expression; the distribution is a concrete manifestation (a file, an access URL); the repository catalogues assets.
- **Typing by value:** the kind of asset is a `dct:type` value taken from a controlled vocabulary (CodeList, Ontology, Schema, Taxonomy…). The record structure is the same for every kind.
- **RDF only.** ADMS 2 has no XML serialisation; the XML Schema 1.01 serialises ADMS 1.

## 3. Convergence points

| Notion | CodeMeta 4.0 | ADMS 2 / DCAT 3 | Match |
|---|---|---|---|
| title | `sdo:name` | `dct:title` | exact |
| description | `sdo:description` | `dct:description` | exact |
| keywords | `sdo:keywords` | `dcat:keyword` | exact |
| publisher | `sdo:publisher` | `dct:publisher` | exact |
| creators | `sdo:author` | `dct:creator` | close (order lost) |
| contributors | `sdo:contributor` | `dct:contributor` | exact (order lost) |
| creation, modification, publication dates | `sdo:dateCreated`, `sdo:dateModified`, `sdo:datePublished` | `dct:created`, `dct:modified`, `dct:issued` | exact |
| version | `sdo:version`, `sdo:softwareVersion` | `dcat:version` | exact / close |
| version notes | `sdo:releaseNotes` | `adms:versionNotes` | close |
| licence | `sdo:license` | `dct:license` (on the distribution in DCAT-AP) | exact |
| landing page | `sdo:url` | `dcat:landingPage` | close |
| documentation | `documentation`, `readme`, `sdo:softwareHelp` | `foaf:page` | close / related |
| download | `sdo:downloadUrl` | `dcat:downloadURL` (distribution) | exact |
| file format, size | `sdo:encodingFormat`, `sdo:fileSize` | `dcat:mediaType` / `dct:format`, `dcat:byteSize` (distribution) | close |
| parts | `sdo:hasPart`, `sdo:isPartOf` | `dct:hasPart` / `adms:includedAsset`, `dct:isPartOf` | exact |
| status | `developmentStatus` | `adms:status` | related (different vocabularies) |
| contact | `sdo:contactPoint` | `dcat:contactPoint` | close |
| language of text values | `@language` tags | `@language` tags | identical mechanism |

Overall, for the 78 CodeMeta properties:

| Mapping (SKOS) | Count |
|---|---|
| `skos:exactMatch` | 16 |
| `skos:closeMatch` | 16 |
| `skos:broadMatch` | 4 |
| `skos:relatedMatch` | 25 |
| no equivalent | 17 |

The W3C itself publishes a non-normative alignment between DCAT and schema.org ([DCAT 3, Appendix B](https://www.w3.org/TR/vocab-dcat-3/#dcat-sdo)), which confirms the core correspondences: `dct:title` ↔ `sdo:name`, `dcat:landingPage` ↔ `sdo:url`, `dcat:distribution` ↔ `sdo:distribution`, `dcat:Distribution` ↔ `sdo:DataDownload`, `dcat:DataService` ↔ `sdo:WebAPI`, `dcat:Relationship` ↔ `sdo:Role`.

## 4. Divergences

### 4.1 Levels of description

This is the main structural divergence.

- CodeMeta puts distribution properties (`sdo:downloadUrl`, `sdo:fileSize`, `sdo:encodingFormat`, `sdo:license`, `sdo:installUrl`) on the software node.
- ADMS and DCAT put them on `AssetDistribution` / `dcat:Distribution`. DCAT-AP 3.0.1 only accepts `dct:license` on distributions, catalogues and data services, not on datasets.
- CodeMeta has no repository level: `sdo:codeRepository` is a link to a version control system, not a catalogue. In the registry, the registry itself is the ADMS repository.
- CodeMeta has no record level either: nothing describes the description itself (who wrote it, when, in which language). ADMS 1 XML had `MetadataDate`, `MetadataPublisher` and `MetadataLanguage`; DCAT has `dcat:CatalogRecord`.

The official CodeMeta → DCAT 3 crosswalk maps `sdo:codeRepository` to `dcat:accessURL` and `sdo:downloadUrl` to `dcat:downloadURL`, which are distribution properties, without saying how to split a CodeMeta record into an asset and its distributions. Any converter has to make that decision.

### 4.2 Typing

- CodeMeta types by class; DCAT has **no software class**. `dcat:Resource` is “not intended to be used directly”, and describing software as a `dcat:Dataset` would be a semantic stretch. A registry profile has to declare `adms:Asset` as a subclass of `dcat:Resource` (or of `dcat:Dataset`, as the ADMS 2 specification suggests for semantic assets).
- ADMS types by value. The ADMS asset type vocabulary has twelve values (CodeList, CoreComponent, DomainModel, InformationExchangePackageDescription, Mapping, NameAuthorityList, Ontology, Schema, ServiceDescription, SyntaxEncodingScheme, Taxonomy, Thesaurus), with **no value for software, markup languages or specifications**. The registry needs its own extension vocabulary.

### 4.3 Notions missing from CodeMeta that the registry needs

| Notion | ADMS / DCAT term | Why it matters for an XML registry |
|---|---|---|
| conformance to a standard | `dct:conformsTo` | links a tool to the standards it implements, a schema to the language it defines |
| schema language | `adms:representationTechnique` | RelaxNG, XMLSchema, DTD and Schematron are values of the ADMS vocabulary |
| language of the resource | `dct:language` | `sdo:inLanguage` exists but is not in the CodeMeta 4.0 context |
| structured identifier | `adms:identifier` → `adms:Identifier` (notation, issuing agency) | standards carry identifiers issued by bodies (ISO, W3C, OASIS) |
| version links | `dcat:hasVersion`, `dcat:previousVersion`, `dcat:hasCurrentVersion` | standards and languages evolve through numbered versions |
| samples, translations | `adms:sample`, `adms:translation` | example documents, translated specifications |
| interoperability level | `adms:interoperabilityLevel` | legal, organisational, semantic, technical |
| theme | `dcat:theme` with a taxonomy | classification of the registry's contents |

### 4.4 Notions missing from ADMS and DCAT

Everything specific to software has no equivalent: `sdo:programmingLanguage`, `sdo:runtimePlatform`, `sdo:operatingSystem`, the hardware requirements, `issueTracker`, `continuousIntegration`, `sdo:featureList`, `sdo:funding` (grants), `sdo:review`. `sdo:softwareRequirements` maps closely to `dct:requires`. Some of these have exact matches in DOAP (`doap:repository`, `doap:bug-database`), outside DCAT.

### 4.5 Agents and roles

- CodeMeta uses `sdo:Person` and `sdo:Organization` (`sdo:givenName`, `sdo:familyName`, `sdo:affiliation`); DCAT uses `foaf:Agent` for creators and publishers and `vcard:Kind` for contact points.
- Author order is lost in DCAT, where `dct:creator` is unordered.
- CodeMeta’s qualified roles (`sdo:Role`, `sdo:maintainer`, `sdo:funder`, `sdo:sponsor`, `sdo:editor`) map to `prov:qualifiedAttribution` with `dcat:hadRole` in DCAT, which needs a role vocabulary (for instance the ISO 19115 role codes).

### 4.6 Controlled vocabularies

- **Status:** CodeMeta recommends the [repostatus.org](https://www.repostatus.org) vocabulary for `developmentStatus` (project activity: concept, wip, active, inactive, suspended, abandoned, unsupported, moved). `adms:status` describes the asset life cycle. ADMS 2 only gives it the range `skos:Concept`, with no mandatory vocabulary; its examples use the ADMS 1.0 status code list (`http://purl.org/adms/status/`: Completed, UnderDevelopment, Deprecated, Withdrawn). A mapping is possible but lossy (see 7.4). DCAT-AP 3.0.1 only allows `adms:status` on distributions and catalogue records, not on datasets. On distributions, it requires the EU Publications Office Distribution Status vocabulary, restricted by its usage note to the same four values (`COMPLETED`, `DEPRECATED`, `DEVELOP`, `WITHDRAWN`).
- **Formats:** CodeMeta uses free text or MIME types; DCAT-AP expects concepts from the EU Publications Office file-type vocabulary or IANA media types.

### 4.7 Remarks on the official CodeMeta → DCAT 3 crosswalk

The CodeMeta 4.0 release notes state that the crosswalk table is not yet aligned with the 4.0 vocabulary. Of the 40 properties it maps, after analysis we propose a different target for seven:

| CodeMeta | Official crosswalk | Proposed here | Reason |
|---|---|---|---|
| `sdo:copyrightHolder` | `dcterms:rights` | `dct:rightsHolder` | `dct:rights` expects a rights statement, not an agent |
| `sdo:sameAs` | `dcat:qualifiedRelation` | `owl:sameAs` (or `dct:relation`) | a qualified relation needs a role; sameAs is an identity link |
| `readme`, `buildInstructions` | `dcat:qualifiedRelation` | `foaf:page` | DCAT-AP uses `foaf:page` for documentation |
| `referencePublication` | `dcat:qualifiedRelation` | `dct:isReferencedBy` | exact notion, supported by DCAT-AP |
| `issueTracker`, `continuousIntegration` | `dcat:qualifiedRelation` | no DCAT equivalent | a generic qualified relation loses the meaning; DOAP is a better target |

The crosswalk also maps `sdo:encoding` to `dct:conformsTo`, although conformance to a standard is a different notion (and `sdo:encoding` is not in the CodeMeta 4.0 context).

## 5. Representation options: advantages and drawbacks

### 5.1 Flat record (CodeMeta) vs layered record (ADMS/DCAT)

| | Flat | Layered |
|---|---|---|
| Editing | one block per resource, simple | asset and distributions are separate blocks |
| Several files per resource (schema in RNG and XSD, several releases) | not expressible: one `sdo:downloadUrl`, one format | natural: one distribution per file, each with its format, licence and schema language |
| Export to `codemeta.json` | direct | needs flattening: choose the distribution(s) to merge |
| Export to DCAT | needs splitting, with heuristics | direct |
| Fit with the registry | poor for schemas and specifications | good for every kind of resource |

### 5.2 Typing by element name vs generic record with a type value

| | Element per type (`<SoftwareSourceCode>`) | Generic record + type (`<resource type="…">`) |
|---|---|---|
| Grammar-based validation | strong: each element has its own content model | requires co-occurrence constraints or Schematron |
| Several types at once | needs an extra mechanism | natural |
| Fidelity to RDF/JSON-LD | asymmetric: one "main" type | faithful: types are values |
| One record structure for all kinds | no | yes, as in ADMS |
| Editor guidance per kind | built in | possible (see 5.5) |

### 5.3 Element names

| Option | Advantages | Drawbacks |
|---|---|---|
| schema.org / CodeMeta names (`name`, `author`, `license`) | 1:1 with `codemeta.json`; widely known; reuses the existing CodeMeta XML schema | DCAT export needs a mapping (provided by the crosswalk) |
| Dublin Core / DCAT names (`title`, `creator`, `issued`) | 1:1 with the DCAT export; familiar to librarians | CodeMeta export needs a mapping; software terms still come from CodeMeta |
| Neutral names specific to the registry | free choice | a third vocabulary to document and maintain; mappings in both directions |

### 5.4 Editing format

| Format | Advantages | Drawbacks |
|---|---|---|
| XML with RELAX NG and Schematron | guided editing (oXygen), grammar validation, XSLT tooling, fits the XML community the registry serves | needs mappings to RDF |
| JSON-LD | native for CodeMeta | weak editing support; validation by JSON Schema or SHACL only |
| Turtle | native for DCAT/ADMS | no guided editing; validation by SHACL only |
| RDF/XML | XML tooling | the same graph has many XML forms, so it cannot be constrained by a grammar |

### 5.5 Editor guidance depending on the resource kind

A generic record can still offer kind-specific guidance:

- **RELAX NG co-occurrence:** the content model of the record can depend on the value of its type (a choice between `type = "software"` followed by the software properties, and other branches). Validation works everywhere; whether oXygen’s content completion follows such constraints has to be tested.
- **oXygen content completion configuration (`cc_config.xml`):** it can filter proposals per element, but its paths only accept **attribute** conditions (for example `resource[@kind = 'software']`), not conditions on child elements. Kind-dependent completion therefore requires the kind to be an attribute of the record.
- **Schematron Quick Fixes (SQF):** they accept any XPath and can offer actions such as “add the software properties”, but they are not completion proposals.

## 6. Previous attempts

### 6.1 ADMS 1 and its XML Schema (2012)

ADMS 1.00 was published by the ISA Programme in April 2012, with a UBL-based XML Schema (1.00 in April 2012, 1.01 in May 2012). It was then refined into a W3C Working Group Note (August 2013), which was not revised afterwards. ADMS 1 tied the vocabulary to DCAT, which forced re-alignment each time DCAT changed; this is the reason given by ADMS 2 for decoupling the two.

The 1.01 XML Schema has no element for authors or creators (only publishers) and no software-specific elements. The registry’s first records use it; the crosswalk includes an `adms_1_xml` column to support their migration.

### 6.2 ADMS.SW (2012)

ADMS.SW (first named ADMS.F/OSS) was the European Commission’s attempt to describe software with ADMS, released as version 1.00 on 29 June 2012 for the Joinup federation of software catalogues. It reused DOAP, SPDX, ISO 19770-2, ADMS and the Trove software map, and separated the software from the project that produces it.

ADMS.SW is now marked as deprecated and archived on Interoperable Europe, with the note that it has been replaced by ADMS. Its lesson for the registry: a dedicated merged vocabulary, with its own namespace, has to be maintained alongside every vocabulary it reuses. A profile that only reuses existing terms avoids that burden.

### 6.3 ADMS-AP

SEMIC maintained an ADMS application profile for Joinup (ADMS-AP; version 2.01 is distributed in a file dated May 2016), independently of the W3C Note. It is the practical precedent for an ADMS-based DCAT profile, which is what ADMS 2 now recommends.

### 6.4 DCAT ↔ schema.org alignment

DCAT 2 and DCAT 3 include a non-normative alignment with schema.org (DCAT 3, Appendix B, with a machine-readable mapping). It covers catalogues, datasets, distributions and data services, but not software.

### 6.5 CodeMeta crosswalks

CodeMeta publishes crosswalks to about forty formats, including DCAT, DCAT 3, DOAP, SPDX 2.3, DataCite, Zenodo and publiccode. They are tables from CodeMeta to each target, not two-way mappings, and the 4.0 release notes state they are not yet aligned with the new vocabulary. The CodeMeta community has announced a move to SSSOM-based crosswalks, which would make them machine-processable mappings with explicit match types.

### 6.6 This repository

The registry already has a RELAX NG schema for CodeMeta 4.0 in XML, with Schematron rules and an XSLT export to `codemeta.json`. It was tested against the official CodeMeta examples by comparing normalised RDF graphs. It supports language tags (`xml:lang` → `@language`) and several types per node. Its software property set can be reused as the software module of the strategy below.

## 7. Proposed strategy

### 7.1 Principles

1. **One editing format, several publication formats.** Records are edited in XML; `codemeta.json` and DCAT-AP RDF are generated, never edited.
2. **No new RDF vocabulary.** Every XML element maps to an existing term (schema.org, CodeMeta, ADMS, DCAT, Dublin Core, FOAF, vCard, PROV). Notions without a term in these vocabularies are not invented.
3. **The crosswalk is the reference.** The mapping table drives both exports and their tests. It should move to SSSOM, in line with CodeMeta’s plans.
4. **Validation at both ends.** RELAX NG and Schematron guide editing; SHACL (DCAT-AP shapes plus registry shapes) and JSON-LD round-trip tests check the exports.

### 7.2 Record structure

```xml
<registry>                                   <!-- adms:AssetRepository / dcat:Catalog -->
  <resource id="https://…/tei-p5" kind="markup-language">   <!-- adms:Asset -->
    <name xml:lang="en">TEI P5</name>
    <description xml:lang="en">…</description>
    <status>Completed</status>               <!-- adms:status -->
    <version>4.10.2</version>
    <conformsTo>https://www.w3.org/TR/xml/</conformsTo>
    <publisher>…</publisher>
    <distribution>                           <!-- adms:AssetDistribution -->
      <downloadUrl>…/tei_all.rng</downloadUrl>
      <representationTechnique>RelaxNG</representationTechnique>
      <encodingFormat>application/xml</encodingFormat>
      <license>…</license>
    </distribution>
  </resource>
</registry>
```

- **Three levels**, as in ADMS: the registry, its resources, their distributions.
- **A generic `resource` element** with a `kind` attribute taking one value from a registry vocabulary (markup language, specification, schema, software, application, service…). The kind determines the expected properties (RELAX NG co-occurrence, Schematron, oXygen `cc_config.xml`) and maps to a `dct:type` concept and to RDF classes. For software, these are `adms:Asset` and `sdo:SoftwareSourceCode`.
- **Additional types** stay possible through the existing `type` attribute.
- **One record per resource and per version** (to be decided, see 8), linked with `dcat:hasVersion` / `dcat:previousVersion`.

### 7.3 Element vocabulary

- **Common core, for every kind:** schema.org / CodeMeta names where an exact or close match exists (`name`, `description`, `keywords`, `author`, `contributor`, `publisher`, `dateCreated`, `dateModified`, `datePublished`, `version`, `url`, `documentation`, `hasPart`, `isPartOf`), so that the CodeMeta export stays 1:1 and the existing schema is reused.
- **ADMS/DCAT additions, for every kind:** `status`, `conformsTo`, `language`, `identifier` (structured: notation and issuing agency), `versionNotes`, `sample`, `translation`, `theme`, `interoperabilityLevel`, version links.
- **Distribution:** `downloadUrl`, `accessUrl`, `encodingFormat`, `fileSize`, `license`, `representationTechnique`, `status`.
- **Software module** (kinds software and application): the remaining CodeMeta properties (`codeRepository`, `programmingLanguage`, `softwareRequirements`, `runtimePlatform`, `operatingSystem`, `issueTracker`, `continuousIntegration`, `readme`, `funding`…).

### 7.4 Controlled vocabularies

| Notion | Vocabulary |
|---|---|
| resource kind | registry vocabulary (SKOS), mapped to the ADMS asset types where they exist (Schema, Ontology, CodeList…) |
| status | ADMS 1.0 status code list on resources; EU Distribution Status on distributions (required by DCAT-AP); repostatus.org kept for software, with the mapping below |
| schema language | ADMS representation techniques (RelaxNG, XMLSchema, DTD, Schematron…), extended by the registry for ODD, NVDL, XSLT and XProc, which are missing |
| file format | IANA media types / EU Publications Office file types |
| licence | SPDX licence list |
| language | BCP 47 tags (EU Publications Office language authority for DCAT-AP) |
| agent roles | ISO 19115 role codes |

Proposed mapping between repostatus.org and the status vocabularies (lossy, to be validated; the ADMS 1.0 and EU lists correspond one to one):

| repostatus.org | ADMS 1.0 status | EU Distribution Status |
|---|---|---|
| concept, wip, suspended | UnderDevelopment | DEVELOP |
| active, inactive | Completed | COMPLETED |
| unsupported, moved | Deprecated | DEPRECATED |
| abandoned | Withdrawn | WITHDRAWN |

### 7.5 Exports

1. **`codemeta.json`** for software and application resources. The existing XSLT is extended to flatten the resource and its main distribution (`downloadUrl`, `fileSize`, `encodingFormat`, `license`). Properties without a CodeMeta term (`conformsTo`, `representationTechnique`, `language`) are left out, or written with explicit schema.org IRIs where schema.org has a term (`sdo:inLanguage`).
2. **DCAT-AP-compatible RDF** (Turtle and JSON-LD) for the whole registry: one `dcat:Catalog`, one `adms:Asset` per resource, one `adms:AssetDistribution` per distribution, and a registry profile declaring `adms:Asset` as a subclass of `dcat:Resource`. Validated with the DCAT-AP 3.0.1 SHACL shapes plus registry shapes.
3. **Optionally, schema.org JSON-LD embedded in the registry’s web pages**, for search engines, following the DCAT ↔ schema.org alignment.

### 7.6 Migration

Records written with the ADMS 1.01 XML Schema are converted by XSLT, using the `adms_1_xml` column of the crosswalk. The ADMS 1 notions without an ADMS 2 term (`MetadataDate`, `MetadataPublisher`, `MetadataLanguage`) go to the record level (`dcat:CatalogRecord`).

### 7.7 Phases

1. Agree on the record structure, the `kind` vocabulary and the open decisions below.
2. Write the RELAX NG schema of the common core and of the distribution; reuse the CodeMeta schema as the software module.
3. Write the Schematron rules and the oXygen framework (`cc_config.xml`, templates, Schematron Quick Fixes).
4. Write the two exports, with round-trip tests (normalised RDF comparison) and SHACL validation.
5. Migrate the existing records; publish the crosswalk as SSSOM.

## 8. Open decisions

1. **Version granularity:** one record per version of a standard or tool (TEI P5 4.10.2), one record per work with nested versions, or both, linked by `dcat:hasVersion`.
2. **Licence level:** on the resource (CodeMeta, DCAT 3) or on each distribution (DCAT-AP). Duplicating it on both levels is possible, but must stay consistent.
3. **Resource kinds:** the list of kinds and the properties each one requires.
4. **Form of the kind:** a `kind` attribute (needed for kind-dependent completion in oXygen) or `type` child elements (closer to JSON-LD).
5. **Namespace:** the XML namespace of the editing format (currently the provisional `urn:markup-registry:codemeta:4.0`).
6. **Record-level metadata:** whether to describe each record (date, author and language of the description) as DCAT does with `dcat:CatalogRecord`.

## Appendix: references

- CodeMeta 4.0: <https://github.com/codemeta/codemeta/releases/tag/4.0>; crosswalks: <https://github.com/codemeta/codemeta/tree/4.0/crosswalks>
- ADMS 2.00: <https://github.com/SEMICeu/ADMS> (release 2.00 and `drafts/latest`); vocabulary: <http://www.w3.org/ns/adms>
- ADMS W3C Working Group Note (2013): <https://www.w3.org/TR/vocab-adms/>
- ADMS controlled vocabularies (SKOS 1.00, European Commission, 2012): <http://purl.org/adms/>; status code list: <http://purl.org/adms/status/>
- DCAT 3, W3C Recommendation (22 August 2024): <https://www.w3.org/TR/vocab-dcat-3/>; alignment with schema.org: <https://www.w3.org/TR/vocab-dcat-3/#dcat-sdo>
- DCAT-AP 3.0.1: <https://github.com/SEMICeu/DCAT-AP> (release 3.0.1, SHACL shapes)
- EU Vocabularies, Distribution Status: <http://publications.europa.eu/resource/authority/distribution-status>
- ADMS.SW: <https://interoperable-europe.ec.europa.eu/collection/semic-support-centre/solution/asset-description-metadata-schema-software>
- ADMS-AP 2.01: <https://interoperable-europe.ec.europa.eu/sites/default/files/distribution/2016-05/adms-ap_version_2.01.pdf>
- repostatus.org: <https://www.repostatus.org/>
