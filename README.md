# markup-registry

An XML format designed for a curated registry of descriptive markup languages, standards, software, and applications. Records edited in this format can be exported to CodeMeta 4.0 and ADMS 2 / DCAT-AP 3.0.1.

Documentation: <https://emchateau.github.io/markup-registry/>


| Path | Content |
|---|---|
| `schemas/registry/` | RELAX NG schema of the records |
| `xslt/` | Exports, generation of the value lists, documentation site (`xslt/site/`) |
| `vocabularies/ADMS-AP/` | Git submodule: ADMS vocabularies in SKOS |
| `samples/` | Sample records (`*.registry.xml`) |
| `docs/` | Documentation sources (XHTML 5) and crosswalk |

Clone with `git clone --recurse-submodules`, or run `git submodule update --init`.

```sh
# Validate
jing schemas/registry/registry.rng samples/*.registry.xml

# Export a software record to CodeMeta
saxon -s:record.xml -xsl:xslt/registry2codemeta.xsl -o:codemeta.json

# Export a record or a registry to DCAT-AP (RDF/XML)
saxon -s:record.xml -xsl:xslt/registry2dcat.xsl -o:record.rdf

# Regenerate the ADMS value lists
saxon -s:vocabularies/ADMS-AP/purl.org/ADMS_SKOS_v1.00.rdf -xsl:xslt/skos2rng.xsl \
      -o:schemas/registry/adms-vocabularies.rng prefix=adms

# Build the documentation site in _site/
saxon -xsl:xslt/site/site.xsl -it
```
