# CodeMeta and ADMS: model convergence for the XML standards and tools registry

*Analysis and proposal — December 2026*

## Summary

The registry has to describe quite different resources: computing standards, XML-based languages and specifications, and the software and applications that work with them. Two metadata models are good candidates for this.

- **CodeMeta 4.0** is a schema.org-based vocabulary for software, published as JSON-LD (`codemeta.json`).
- **ADMS 2.00** is a minimal vocabulary for “semantic assets” (schemas, code lists, ontologies…), meant to be used inside a DCAT profile and published as RDF.

Comparing them, four things stand out.

1. **They share a descriptive core.** Of the 78 CodeMeta properties, 32 have an exact or close equivalent in ADMS 2 / DCAT 3, mostly through Dublin Core terms (`title`, `description`, `dates`, `keywords`, `licence`, `publisher`, `creator`, `version`).
2. **Their structures differ.** CodeMeta puts everything about a piece of software on a single node. ADMS and DCAT separate the asset (the work) from its distributions (files or access points) and from the repository that catalogues it, so download URLs, file formats and licences belong to the distribution.
3. **Each covers what the other lacks.** CodeMeta cannot say which standard a resource conforms to, which schema language it is written in, what language it is in, nor give a structured identifier or link versions together — precisely what a registry of XML standards needs. DCAT and ADMS, for their part, know nothing about software: source repositories, dependencies, runtime requirements, programming languages.
4. **They type resources differently.** In CodeMeta the RDF class (`@type`) says what a resource is and which properties apply. ADMS keeps one structure for every kind of asset and gives the kind as a value from a controlled vocabulary (`dct:type`).

We therefore propose a single XML editing format for the whole registry. It follows the ADMS/DCAT layers (registry, resource, distributions) and uses one generic resource record, whose kind comes from a controlled vocabulary. The software-specific properties of CodeMeta form a separate block, used only for software. Two exports are generated from the XML: `codemeta.json` for software, and DCAT-AP-compatible RDF for the whole registry. No new RDF vocabulary is needed, since every XML element maps to an existing term.

This proposal is now implemented as a RELAX NG schema and two XSLT exports, described in section 7. The full term-by-term mapping is in [`crosswalk-codemeta-adms.csv`](crosswalk-codemeta-adms.csv).

## 1. Scope and sources

| Specification | Version used | Status |
|---|---|---|
| CodeMeta | 4.0, released 29 September 2026 (context `https://w3id.org/codemeta/4.0`) | Current release |
| ADMS | 2.00, released 21 June 2023 by SEMIC; a later draft adds guidance on `adms:Identifier` | Current release |
| DCAT | 3, W3C Recommendation of 22 August 2024 | Current release |
| DCAT-AP | 3.0.1, released 4 June 2026 | Current release |
| ADMS XML Schema | 1.01 (UBL-based, implementing ADMS 1.00), 30 May 2012 | For reference |
| ADMS controlled vocabularies | ADMS SKOS 1.00 (`http://purl.org/adms/…`) | Used in the ADMS 2 examples, not mandated by the specification |

The analysis is based on the published files: the CodeMeta context and definitions (`codemeta.jsonld`, `codemeta_all.jsonld`), the official CodeMeta → DCAT 3 crosswalk, the ADMS 2 vocabulary (`adms.ttl`) and specification, the DCAT 3 Recommendation and the DCAT-AP 3.0.1 SHACL shapes.

The report and the crosswalk use these prefixes:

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

CodeMeta describes **one piece of software**. It builds on schema.org (`sdo:SoftwareSourceCode`, `sdo:SoftwareApplication`) and adds thirteen terms of its own in the `codemeta:` namespace, such as `issueTracker`, `readme`, `developmentStatus` and `continuousIntegration`.

The structure is flat: every property sits on the software node, and only agents (`sdo:Person`, `sdo:Organization`), roles (`sdo:Role`), grants and languages are nested nodes. The type is an RDF class (`@type`), and the class determines which properties apply. Author order matters, since `sdo:author` and `sdo:contributor` are ordered JSON-LD lists.

CodeMeta is published as JSON-LD, and the context defines which terms are valid: a term missing from the context is silently dropped when the document is expanded.

### ADMS 2.00

ADMS is deliberately small: four classes (`Asset`, `AssetDistribution`, `AssetRepository`, `Identifier`) and thirteen properties (`status`, `representationTechnique`, `interoperabilityLevel`, `versionNotes`, `identifier`, `sample`, `translation`, `includedAsset`, `prev`, `next`, `last`, `supportedSchema`, `schemaAgency`).

Since version 2 it no longer depends on DCAT, but the specification recommends building a DCAT profile that includes the ADMS terms. In such a profile, `AssetRepository`, `Asset` and `AssetDistribution` correspond to `dcat:Catalog`, `dcat:Dataset` and `dcat:Distribution`, and titles, descriptions, dates and licences come from DCAT and Dublin Core.

The three levels follow FRBR: the asset is the work and its expression, the distribution a concrete manifestation (a file, an access URL), and the repository catalogues the assets. The kind of asset is not a class but a `dct:type` value from a controlled vocabulary (CodeList, Ontology, Schema, Taxonomy…), so the record structure is the same for every kind.

ADMS 2 exists only in RDF. The XML Schema 1.01 serialises ADMS 1, not ADMS 2.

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

Across the 78 CodeMeta properties, the matches break down as follows:

| Mapping (SKOS) | Count |
|---|---|
| `skos:exactMatch` | 16 |
| `skos:closeMatch` | 16 |
| `skos:broadMatch` | 4 |
| `skos:relatedMatch` | 25 |
| no equivalent | 17 |

The W3C publishes its own non-normative alignment between DCAT and schema.org ([DCAT 3, Appendix B](https://www.w3.org/TR/vocab-dcat-3/#dcat-sdo)), and it confirms the core correspondences: `dct:title` ↔ `sdo:name`, `dcat:landingPage` ↔ `sdo:url`, `dcat:distribution` ↔ `sdo:distribution`, `dcat:Distribution` ↔ `sdo:DataDownload`, `dcat:DataService` ↔ `sdo:WebAPI`, `dcat:Relationship` ↔ `sdo:Role`.

## 4. Divergences

### 4.1 Levels of description

The biggest difference between the two models is structural. CodeMeta puts the distribution properties (`sdo:downloadUrl`, `sdo:fileSize`, `sdo:encodingFormat`, `sdo:license`, `sdo:installUrl`) on the software node, whereas ADMS and DCAT put them on `AssetDistribution` / `dcat:Distribution`. DCAT-AP 3.0.1 goes further and accepts `dct:license` only on distributions, catalogues and data services, not on datasets.

CodeMeta has no repository level either: `sdo:codeRepository` points to a version control system, not to a catalogue. In our case, the registry itself plays the role of the ADMS repository. Nor does CodeMeta have a record level, describing the description itself (who wrote it, when, in which language). ADMS 1 XML had `MetadataDate`, `MetadataPublisher` and `MetadataLanguage` for this, and DCAT has `dcat:CatalogRecord`.

The official CodeMeta → DCAT 3 crosswalk maps `sdo:codeRepository` to `dcat:accessURL` and `sdo:downloadUrl` to `dcat:downloadURL`, both distribution properties, but does not say how to split a CodeMeta record into an asset and its distributions. Every converter has to decide this for itself.

### 4.2 Typing

CodeMeta types by class, and DCAT has **no class for software**. `dcat:Resource` is “not intended to be used directly”, and calling software a `dcat:Dataset` stretches the meaning. A registry profile therefore has to declare `adms:Asset` as a subclass of `dcat:Resource`, or of `dcat:Dataset` as the ADMS 2 specification suggests for semantic assets.

ADMS types by value, but its asset type vocabulary has twelve values (CodeList, CoreComponent, DomainModel, InformationExchangePackageDescription, Mapping, NameAuthorityList, Ontology, Schema, ServiceDescription, SyntaxEncodingScheme, Taxonomy, Thesaurus) and **none for software, markup languages or specifications**. The registry needs its own extension vocabulary.

### 4.3 What the registry needs and CodeMeta lacks

| Notion | ADMS / DCAT term | Why it matters for an XML registry |
|---|---|---|
| conformance to a standard | `dct:conformsTo` | links a tool to the standards it implements, a schema to the language it defines |
| schema language | `adms:representationTechnique` | RelaxNG, XMLSchema, DTD and Schematron are values of the ADMS vocabulary |
| language of the resource | `dct:language` | `sdo:inLanguage` exists but is not in the CodeMeta 4.0 context |
| structured identifier | `adms:identifier` → `adms:Identifier` (notation, issuing agency) | standards carry identifiers issued by bodies (ISO, W3C, OASIS) |
| version links | `dcat:hasVersion`, `dcat:previousVersion`, `dcat:hasCurrentVersion` | standards and languages evolve through numbered versions |
| samples, translations | `adms:sample`, `adms:translation` | example documents, translated specifications |
| interoperability level | `adms:interoperabilityLevel` | legal, organisational, semantic, technical |
| theme | `dcat:theme` with a taxonomy | classification of the registry’s contents |

### 4.4 What ADMS and DCAT lack

Nothing specific to software has an equivalent: `sdo:programmingLanguage`, `sdo:runtimePlatform`, `sdo:operatingSystem`, the hardware requirements, `issueTracker`, `continuousIntegration`, `sdo:featureList`, `sdo:funding` (grants), `sdo:review`. Only `sdo:softwareRequirements` comes close, with `dct:requires`. DOAP has exact matches for some of these (`doap:repository`, `doap:bug-database`), but it lies outside DCAT.

### 4.5 Agents and roles

CodeMeta describes agents with `sdo:Person` and `sdo:Organization` (`sdo:givenName`, `sdo:familyName`, `sdo:affiliation`). DCAT uses `foaf:Agent` for creators and publishers, and `vcard:Kind` for contact points. Since `dct:creator` is unordered, author order is lost on the way to DCAT.

CodeMeta’s qualified roles (`sdo:Role`, `sdo:maintainer`, `sdo:funder`, `sdo:sponsor`, `sdo:editor`) become `prov:qualifiedAttribution` with `dcat:hadRole` in DCAT, which in turn needs a role vocabulary such as the ISO 19115 role codes.

### 4.6 Controlled vocabularies

The two models do not describe status in the same way. CodeMeta recommends the [repostatus.org](https://www.repostatus.org) vocabulary for `developmentStatus`, which is about project activity (concept, wip, active, inactive, suspended, abandoned, unsupported, moved). `adms:status` is about the life cycle of the asset. ADMS 2 only gives it the range `skos:Concept`, without imposing a vocabulary, but its examples use the ADMS 1.0 status code list (`http://purl.org/adms/status/`: Completed, UnderDevelopment, Deprecated, Withdrawn). The two can be mapped, with some loss (see 7.4). DCAT-AP 3.0.1 adds its own constraint: `adms:status` is allowed only on distributions and catalogue records, not on datasets, and on distributions it must come from the EU Publications Office Distribution Status vocabulary, whose usage note restricts it to the same four values (`COMPLETED`, `DEPRECATED`, `DEVELOP`, `WITHDRAWN`).

Formats differ too: CodeMeta uses free text or MIME types, while DCAT-AP expects concepts from the EU Publications Office file-type vocabulary or IANA media types.

### 4.7 Remarks on the official CodeMeta → DCAT 3 crosswalk

The CodeMeta 4.0 release notes say that the crosswalk table is not yet aligned with the 4.0 vocabulary. Of the 40 properties it maps, we would choose a different target for seven:

| CodeMeta | Official crosswalk | Proposed here | Reason |
|---|---|---|---|
| `sdo:copyrightHolder` | `dcterms:rights` | `dct:rightsHolder` | `dct:rights` expects a rights statement, not an agent |
| `sdo:sameAs` | `dcat:qualifiedRelation` | `owl:sameAs` (or `dct:relation`) | a qualified relation needs a role; sameAs is an identity link |
| `readme`, `buildInstructions` | `dcat:qualifiedRelation` | `foaf:page` | DCAT-AP uses `foaf:page` for documentation |
| `referencePublication` | `dcat:qualifiedRelation` | `dct:isReferencedBy` | exact notion, supported by DCAT-AP |
| `issueTracker`, `continuousIntegration` | `dcat:qualifiedRelation` | no DCAT equivalent | a generic qualified relation loses the meaning; DOAP is a better target |

The crosswalk also maps `sdo:encoding` to `dct:conformsTo`, although conforming to a standard is a different notion (and `sdo:encoding` is not in the CodeMeta 4.0 context).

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
| Fidelity to RDF/JSON-LD | asymmetric: one “main” type | faithful: types are values |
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

### 5.5 Guiding the editor according to the kind of resource

A generic record does not rule out guidance specific to each kind. There are several ways to provide it.

- **RELAX NG co-occurrence.** The content model can depend on the value of the type, with a choice between `type = "software"` followed by the software properties and the other branches. Validation works in every tool; whether oXygen’s content completion follows such constraints has to be tested.
- **oXygen content completion configuration (`cc_config.xml`).** It can filter proposals per element, but its paths only accept conditions on **attributes** (for example `resource[@kind = 'software']`), not on child elements. Kind-dependent completion then requires the kind to be an attribute of the record.
- **Schematron Quick Fixes (SQF).** They accept any XPath and can offer actions such as “add the software properties”, but these are actions, not completion proposals.
- **A grouping element.** The type-specific properties go in a child element (`software`) that the grammar allows only for the matching types, so editors propose them only there, without any configuration. This is the option we chose (section 7.2).

## 6. Previous attempts

### 6.1 ADMS 1 and its XML Schema (2012)

The ISA Programme published ADMS 1.00 in April 2012, together with a UBL-based XML Schema (1.00 in April, 1.01 in May). It then became a W3C Working Group Note in August 2013, which has not been revised since. ADMS 1 was tied to DCAT and had to be realigned whenever DCAT changed — the reason ADMS 2 gives for separating the two.

The 1.01 XML Schema has no element for authors or creators, only for publishers, and nothing specific to software. The registry’s first records were written with it, which is why the crosswalk has an `adms_1_xml` column to help migrate them.

### 6.2 ADMS.SW (2012)

ADMS.SW (first called ADMS.F/OSS) was the European Commission’s attempt to describe software with ADMS. Version 1.00 came out on 29 June 2012 for the Joinup federation of software catalogues. It combined DOAP, SPDX, ISO 19770-2, ADMS and the Trove software map, and distinguished the software from the project that produces it.

ADMS.SW is now deprecated and archived on Interoperable Europe, with a note saying that ADMS replaces it. The lesson for us is that a merged vocabulary with its own namespace has to be kept in step with every vocabulary it borrows from, whereas a profile that only reuses existing terms avoids that work.

### 6.3 ADMS-AP

SEMIC maintained an ADMS application profile for Joinup (ADMS-AP; version 2.01 is distributed in a file dated May 2016), independently of the W3C Note. It is the practical precedent for an ADMS-based DCAT profile, which is what ADMS 2 now recommends.

### 6.4 DCAT ↔ schema.org alignment

DCAT 2 and DCAT 3 include a non-normative alignment with schema.org (DCAT 3, Appendix B, with a machine-readable mapping). It covers catalogues, datasets, distributions and data services, but not software.

### 6.5 CodeMeta crosswalks

CodeMeta publishes crosswalks to about forty formats, including DCAT, DCAT 3, DOAP, SPDX 2.3, DataCite, Zenodo and publiccode. They are one-way tables from CodeMeta to each target, and the 4.0 release notes acknowledge that they have not yet caught up with the new vocabulary. The CodeMeta community plans to move to SSSOM, which would turn them into machine-processable mappings with explicit match types.

## 7. Strategy and implementation

### 7.1 Principles

1. **Edit once, publish in several formats.** Records are edited in XML; `codemeta.json` and DCAT-AP RDF are generated from them and never edited by hand.
2. **No new RDF vocabulary.** Every XML element maps to an existing term (schema.org, CodeMeta, ADMS, DCAT, Dublin Core, FOAF, vCard, PROV). We do not invent terms for notions these vocabularies leave out.
3. **The crosswalk is the reference.** Both exports and their tests follow the mapping table. It should eventually move to SSSOM, in line with CodeMeta’s plans.
4. **Validate at both ends.** RELAX NG (and later Schematron) guides editing; SHACL (the DCAT-AP shapes) and JSON-LD graph comparison check the exports.

These principles are implemented in the RELAX NG schema `schemas/registry/registry.rng` and in two XSLT exports, `xslt/registry2codemeta.xsl` and `xslt/registry2dcat.xsl`. The sample records `samples/*.registry.xml` show the format in use.

### 7.2 Record structure

```xml
<resource xmlns="urn:markup-registry" id="https://tei-c.org/guidelines/p5/"
          kind="markupLanguage" xml:lang="en">      <!-- adms:Asset, dcat:Dataset -->
  <name>TEI P5: Guidelines for Electronic Text Encoding and Interchange</name>
  <assetType>Schema</assetType>                      <!-- dct:type (ADMS asset type) -->
  <keywords>
    <keyword>XML</keyword>
    <keyword>text encoding</keyword>
  </keywords>
  <status>Completed</status>                         <!-- adms:status -->
  <version>4.10.2</version>
  <publisher>
    <organization id="https://tei-c.org/"><name>TEI Consortium</name></organization>
  </publisher>
  <distribution>                                     <!-- adms:AssetDistribution -->
    <accessUrl>https://github.com/TEIC/TEI/releases</accessUrl>
    <representationTechnique>RelaxNG</representationTechnique>
    <license>https://creativecommons.org/licenses/by/3.0/</license>
  </distribution>
  <record>                                           <!-- dcat:CatalogRecord -->
    <language>fr</language>
    <change date="2026-12-06"/>
  </record>
</resource>
```

A software resource also has a `software` element:

```xml
<resource xmlns="urn:markup-registry" kind="software application">
  <name>TEI XSLT Stylesheets</name>
  …
  <software>
    <developmentStatus>active</developmentStatus>
    <codeRepository>https://github.com/TEIC/Stylesheets</codeRepository>
    <softwareRequirements>
      <resource kind="application"><name>Apache Ant</name><version>1.9</version></resource>
    </softwareRequirements>
  </software>
  <distribution>
    <downloadUrl>https://github.com/TEIC/Stylesheets/releases/download/v7.61.0/tei-xsl-7.61.0.zip</downloadUrl>
  </distribution>
</resource>
```

As in ADMS, there are three levels — `registry` (`dcat:Catalog`, `adms:AssetRepository`), `resource` and `distribution` — and each is nested in its parent. A file holds either a single resource or a whole registry.

The `kind` attribute takes one or more of the registry’s kinds: `markupLanguage`, `specification`, `software`, `application`, `webApplication`, `webApi`. For software, it also gives the CodeMeta `@type`. The `software` element, which groups the CodeMeta properties specific to software, is only allowed when `kind` includes a software kind. Editors therefore offer these properties only for software, from the grammar alone and without any `cc_config.xml` — the fourth option of section 5.5. The ADMS asset type is given separately, in `assetType`.

Structured values are written in one of three ways. Agents go in a `person` or `organization` wrapper, related resources in a `resource` wrapper, and other values (a licence, a publication, a grant, a contact point…) have their properties written directly inside the element. Where the schema allows it, the element can simply hold an IRI or a short text instead.

The `id` attribute gives the IRI of a node, be it an agent, a resource or a value described in place. It identifies the node, whereas `url` points to a page about it: think of a DOI and a publisher’s page.

The `record` element describes the record itself: where it can be read online (`url`), who produced it, under which licence and in which language, and the history of its changes (`change`, with a date and, optionally, a free-text type and a person).

Elements can appear in any order, and the order of repeated elements (authors, for instance) is kept.

### 7.3 Element vocabulary

Names are in lowerCamelCase. They come from schema.org / CodeMeta when a term exists there, and otherwise from ADMS / DCAT (`keyword` from `dcat:keyword`, `assetType`, `conformsTo`, `status`…).

- **Resource, every kind:**
  - identification: `name`, `alternateName`, `description`, `identifier` (with an optional `schemaAgency`), `url`, `sameAs`, `relatedLink`, `keywords`, `theme`, `language`, `assetType`;
  - status and versions: `status`, `interoperabilityLevel`, `version`, `releaseNotes`, `previousVersion`, `nextVersion`, `currentVersion`;
  - dates: `dateCreated`, `dateModified`, `datePublished`, `embargoEndDate`;
  - agents: `author`, `contributor` and `maintainer` (with optional `role`, `startDate`, `endDate` attributes), `editor`, `publisher`, `copyrightHolder`, `producer`, `provider`, `funder`, `sponsor`, `funding`, `contactPoint`, `creditText`;
  - rights: `license`, `copyrightYear`, `isAccessibleForFree`;
  - standards and documentation: `conformsTo`, `documentation`, `citation`, `referencePublication`, `review`, `archivedAt`;
  - relations: `hasPart`, `isPartOf`, `sample`, `translation`.
- **Software** (`software` element): `softwareVersion`, `developmentStatus`, `applicationCategory`, `applicationSubCategory`, `featureList`, `programmingLanguage`, `runtimePlatform`, `operatingSystem`, `processorRequirements`, `memoryRequirements`, `storageRequirements`, `permissions`, `softwareRequirements`, `supportingData`, `targetProduct`, `codeRepository`, `issueTracker`, `continuousIntegration`, `readme`, `buildInstructions`, `softwareHelp`, `installUrl`, `citeAsID`, `citeWith`, `hasSourceCode`, `isSourceCodeOf`, `relatedSoftware`.
- **Distribution:** `name`, `description`, `accessUrl`, `downloadUrl`, `encodingFormat`, `fileSize` (bytes), `license`, `conformsTo`, `representationTechnique`, `status`, `language`, `datePublished`, `dateModified`, `documentation`.
- **Registry:** `name`, `description`, `url`, `publisher`, `language`, `dateCreated`, `dateModified`, `license`, `contactPoint`, `themeTaxonomy`, `supportedSchema`, `spatial`.

Each element of the schema carries a note giving its CodeMeta and DCAT terms, which XML editors display during content completion. Every property of the CodeMeta 4.0 context and every ADMS 2 property has a matching element or attribute; the few remaining gaps are listed in section 8.

### 7.4 Controlled vocabularies

| Notion | Element | Vocabulary | Implementation |
|---|---|---|---|
| resource kind | `kind` | registry vocabulary | closed list in the schema; no IRIs yet |
| asset type | `assetType` | ADMS asset types | generated from SKOS |
| status | `status` | ADMS status; EU Distribution Status for distributions | generated from SKOS; mapped by the DCAT export |
| interoperability level | `interoperabilityLevel` | ADMS interoperability levels | generated from SKOS |
| schema language | `representationTechnique` | ADMS representation techniques; an IRI for those missing (ODD, NVDL, XSLT, XProc) | generated from SKOS |
| development status | `developmentStatus` | repostatus.org | closed list in the schema; mapped to ADMS status by the DCAT export |
| file format | `encodingFormat` | IANA media types | text; exported as an IANA IRI |
| licence | `license` | SPDX licence list | IRI |
| language | `language` | BCP 47 | exported with the EU Languages authority for the official EU languages, the Library of Congress ISO 639 IRIs otherwise |
| agent roles | `maintainer`, `provider` | ISO 19115 roles (INSPIRE register) | exported as `custodian` and `resourceProvider` |

The ADMS vocabularies come from the Git submodule `vocabularies/ADMS-AP` (repository SEMICeu/ADMS-AP, file `purl.org/ADMS_SKOS_v1.00.rdf`). From this file, `xslt/skos2rng.xsl` generates the RELAX NG module `schemas/registry/adms-vocabularies.rng`, which the schema includes. A record holds the `skos:notation` of a concept (`Completed`); the DCAT export looks the concept up in the same SKOS file and writes its IRI (`http://purl.org/adms/status/Completed`). Each list is thus maintained in one place only, its source vocabulary.

When a software resource has no `status`, the DCAT export derives one from `developmentStatus` with the table below. The mapping loses some detail, but the ADMS 1.0 and EU lists match one to one.

| repostatus.org | ADMS 1.0 status | EU Distribution Status |
|---|---|---|
| concept, wip, suspended | UnderDevelopment | DEVELOP |
| active, inactive | Completed | COMPLETED |
| unsupported, moved | Deprecated | DEPRECATED |
| abandoned | Withdrawn | WITHDRAWN |

### 7.5 Exports

**`codemeta.json`** (`xslt/registry2codemeta.xsl`) is produced for resources of a software kind. The content of the `software` element and of the distributions is brought up onto the software node: `downloadUrl`, `encodingFormat`, `fileSize`, and the licences of the distributions if the resource has none of its own. An author, contributor or maintainer with a role gets a `Role` node that points to the agent through its `id`. Values that have no CodeMeta term are left out (`assetType`, `status`, `language`, `conformsTo`, version links, `record`…). As a check, the TEI XSLT Stylesheets record, converted to the registry format and exported again, gives exactly the same RDF graph as the original CodeMeta record (URDNA2015 normalisation).

**ADMS 2 / DCAT-AP RDF/XML** (`xslt/registry2dcat.xsl`) works on a single resource or on a whole registry. It produces a `dcat:Catalog` and `adms:AssetRepository` for the registry, an `adms:Asset` and `dcat:Dataset` for each resource (`dcat:DataService` for a web API), an `adms:AssetDistribution` and `dcat:Distribution` for each distribution, and a `dcat:CatalogRecord` for each record. Along the way it applies the DCAT-AP rules:

- a resource with a single licence passes it on to its distributions; since DCAT-AP allows only one licence per distribution, a resource with several licences (dual licensing) keeps them;
- a distribution without `accessUrl` uses its `downloadUrl` as `dcat:accessURL`;
- `codeRepository`, `installUrl` and `archivedAt` become additional distributions, each with a `dcat:accessURL`;
- the status of a distribution uses the EU Distribution Status vocabulary;
- web pages are typed `foaf:Document`;
- the earliest and latest changes of a record give its `dct:issued` and `dct:modified`.

Checked against the DCAT-AP 3.0.1 SHACL shapes, the sample records raise no violations, apart from class checks on IRIs from the EU and IANA vocabularies; these pass once the vocabularies are loaded, as the official validator does.

Some values have no place in DCAT, either because there is no term for them or because no role vocabulary covers them. They are not exported: the `role` attributes, `editor`, `producer`, `funder`, `sponsor`, `funding`, `review`, `address`, `contactType`, `copyrightYear`, `applicationCategory`, `hasSourceCode`, `isSourceCodeOf`, `supportingData`, citations and dependencies given as plain text, and `kind` until the registry vocabulary has IRIs. Author order is also lost, since `dct:creator` is unordered.

A third export could later embed schema.org JSON-LD in the registry’s web pages for search engines, following the DCAT ↔ schema.org alignment. It has not been written yet.

## 8. Decisions

The following points are settled:

- **Licence level.** A licence can be given on the resource and on each distribution; the DCAT export passes a single resource licence on to the distributions.
- **Resource kinds.** `markupLanguage`, `specification`, `software`, `application`, `webApplication` and `webApi`. The ADMS asset type is a separate element.
- **Form of the kind.** A `kind` attribute, with the software properties grouped in a `software` element.
- **Record metadata.** A `record` element, exported as `dcat:CatalogRecord`.

These remain open:

1. **Version granularity.** Should there be one record per version of a standard or tool (TEI P5 4.10.2), one record per work with its versions nested inside, or both, linked by `dcat:hasVersion`?
2. **Registry vocabulary.** The registry’s own concepts (resource kinds, schema languages missing from ADMS) need a base IRI before `kind` can be exported as `dct:type`.
3. **Namespace.** The editing format still uses the provisional namespace `urn:markup-registry`.
4. **Remaining coverage gaps.** Structured identifiers (identifier scheme, its version, IRI of the issuing agency); the ADMS 1 publisher and licence types; the geographic and temporal coverage of resources; and the looser forms CodeMeta allows (free-text `developmentStatus` and `fileSize`, IRIs for `keyword` and `applicationCategory`).
5. **Roles and relations without DCAT terms.** Exporting editor, producer, funder and sponsor, and the qualified relations between pieces of software (`hasSourceCode`, `isSourceCodeOf`, `supportingData`), would require a role vocabulary.
6. **Dual licensing in DCAT-AP**, which allows only one licence per distribution.

## Appendix: references

- CodeMeta 4.0: <https://github.com/codemeta/codemeta/releases/tag/4.0>; crosswalks: <https://github.com/codemeta/codemeta/tree/4.0/crosswalks>
- ADMS 2.00: <https://github.com/SEMICeu/ADMS> (release 2.00 and `drafts/latest`); vocabulary: <http://www.w3.org/ns/adms>
- ADMS W3C Working Group Note (2013): <https://www.w3.org/TR/vocab-adms/>
- ADMS controlled vocabularies (SKOS 1.00, European Commission, 2012): <http://purl.org/adms/>; status code list: <http://purl.org/adms/status/>
- DCAT 3, W3C Recommendation (22 August 2024): <https://www.w3.org/TR/vocab-dcat-3/>; alignment with schema.org: <https://www.w3.org/TR/vocab-dcat-3/#dcat-sdo>
- DCAT-AP 3.0.1: <https://github.com/SEMICeu/DCAT-AP> (release 3.0.1, SHACL shapes)
- EU Vocabularies, Distribution Status: <http://publications.europa.eu/resource/authority/distribution-status>
- EU Vocabularies, Languages: <http://publications.europa.eu/resource/authority/language>
- INSPIRE register, responsible party roles (ISO 19115): <https://inspire.ec.europa.eu/metadata-codelist/ResponsiblePartyRole>
- ADMS-AP repository (ADMS controlled vocabularies in SKOS): <https://github.com/SEMICeu/ADMS-AP>
- ADMS.SW: <https://interoperable-europe.ec.europa.eu/collection/semic-support-centre/solution/asset-description-metadata-schema-software>
- ADMS-AP 2.01: <https://interoperable-europe.ec.europa.eu/sites/default/files/distribution/2016-05/adms-ap_version_2.01.pdf>
- repostatus.org: <https://www.repostatus.org/>
