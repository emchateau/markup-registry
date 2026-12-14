# Changelog

Toutes les modifications notables de ce projet sont consignées dans ce fichier.

Le format suit [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
et le projet adhère au [Semantic Versioning](https://semver.org/lang/fr/spec/v2.0.0.html).

## [Unreleased]

### Added

- Schéma XML ADMS v1.01 (`schemas/ADMS_XML_Schema_v1.01/`).
- Notice ADMS d'exemple pour TEI P5 (`samples/tei-p5.adms.xml`).
- Schéma RELAX NG pour éditer des notices CodeMeta 4.0 en XML
  (`schemas/codemeta-4.0/codemeta.rnc`, et `codemeta.rng` généré par trang).
- Étiquettes de langue `xml:lang` (héritées, converties en `@language`) sur les
  propriétés de texte en langue naturelle des notices CodeMeta.
- Attribut `type` pour déclarer plusieurs types sur un nœud CodeMeta
  (`"@type"` devient un tableau), avec un avertissement Schematron en cas de répétition.
- Règles Schematron complémentaires (`schemas/codemeta-4.0/codemeta.sch`).
- Conversion XSLT 3.0 de la notice XML en `codemeta.json`
  (`schemas/codemeta-4.0/codemeta2json.xsl`).
- Table de correspondance CodeMeta 4.0 ↔ ADMS 2 / DCAT 3 / DCAT-AP 3.0.1 / ADMS 1.01 XML
  (`docs/crosswalk-codemeta-adms.csv`).
- Rapport (en anglais) sur la convergence des modèles et proposition de stratégie
  pour le format XML du registre (`docs/report-codemeta-adms-convergence.md`).
- Notice CodeMeta d'exemple pour les TEI XSLT Stylesheets
  (`samples/tei-stylesheets.codemeta.xml`).

### Changed

- Les termes schema.org sont préfixés par `sdo:` (au lieu de `schema:`) dans la table
  de correspondance et le rapport (`docs/`), qui déclare désormais les préfixes utilisés.

### Fixed

- Statut ADMS : la liste de codes ADMS 1.0 n'est pas imposée par ADMS 2 ; DCAT-AP 3.0.1
  impose le vocabulaire EU Distribution Status sur les distributions (`docs/`).
