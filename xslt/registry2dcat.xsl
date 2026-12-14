<?xml version="1.0" encoding="UTF-8"?>
<!--
  Export of registry records (schemas/registry/registry.rng) to RDF/XML, following
  ADMS 2 and DCAT-AP 3.0.1.

  Input: a registry element (catalogue and all its resources) or a single resource.

  Structure:
    registry       dcat:Catalog, adms:AssetRepository
    resource       adms:Asset, and dcat:Dataset (dcat:DataService for the kind webApi);
                   a nested resource is an adms:Asset only
    distribution   dcat:Distribution, adms:AssetDistribution
    record         dcat:CatalogRecord (foaf:primaryTopic: its resource)
    codeRepository, installUrl, archivedAt
                   an additional distribution, whose dcat:accessURL is the link

  Rules:
    - licences go to the distributions, as DCAT-AP requires: a distribution without a
      licence gets the licence of its resource. DCAT-AP allows one licence per
      distribution, so a resource with several licences (dual licensing), or without
      distribution, keeps them;
    - a distribution without accessUrl gets its downloadUrl as dcat:accessURL, which
      DCAT-AP requires;
    - ADMS values (assetType, status, interoperabilityLevel, representationTechnique)
      are looked up by skos:notation in the ADMS SKOS file; the status of a
      distribution is written with the EU Distribution Status vocabulary;
    - without status, the developmentStatus of a software gives the ADMS status;
    - languages are written with the EU Languages authority for the official EU
      languages, with the Library of Congress ISO 639 IRIs otherwise;
    - author order is lost (dct:creator is unordered).

  Not exported, for lack of a DCAT term or of a role vocabulary: role attributes,
  editor, producer, funder, sponsor, funding, review, address, contactType,
  copyrightYear, kind (registry vocabulary to come), citation as text, citeWith… see
  the CodeMeta: / DCAT: notes of the schema.

  Usage:
    saxon -s:record.xml -xsl:xslt/registry2dcat.xsl -o:record.rdf
-->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:r="urn:markup-registry"
  xmlns:f="urn:markup-registry:functions"
  xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
  xmlns:adms="http://www.w3.org/ns/adms#"
  xmlns:dcat="http://www.w3.org/ns/dcat#"
  xmlns:dct="http://purl.org/dc/terms/"
  xmlns:foaf="http://xmlns.com/foaf/0.1/"
  xmlns:org="http://www.w3.org/ns/org#"
  xmlns:owl="http://www.w3.org/2002/07/owl#"
  xmlns:prov="http://www.w3.org/ns/prov#"
  xmlns:skos="http://www.w3.org/2004/02/skos/core#"
  xmlns:vcard="http://www.w3.org/2006/vcard/ns#"
  exclude-result-prefixes="xs map r f"
  expand-text="yes">

  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>

  <!-- ADMS controlled vocabularies, from the Git submodule -->
  <xsl:param name="adms-skos" as="xs:string"
    select="resolve-uri('../vocabularies/ADMS-AP/purl.org/ADMS_SKOS_v1.00.rdf', static-base-uri())"/>
  <xsl:variable name="adms" select="doc($adms-skos)"/>

  <xsl:variable name="xsd" select="'http://www.w3.org/2001/XMLSchema#'"/>
  <xsl:variable name="eu-authority" select="'http://publications.europa.eu/resource/authority/'"/>

  <!-- Simple properties: element name -> (RDF property, kind of value) -->
  <xsl:variable name="properties" as="map(xs:string, xs:string+)" select="map {
      'alternateName':        ('skos:altLabel',              'text'),
      'citeAsID':             ('dct:identifier',             'plain'),
      'conformsTo':           ('dct:conformsTo',             'iri'),
      'creditText':           ('dct:bibliographicCitation',  'text'),
      'currentVersion':       ('dcat:hasCurrentVersion',     'iri'),
      'dateCreated':          ('dct:created',                'date'),
      'dateModified':         ('dct:modified',               'date'),
      'datePublished':        ('dct:issued',                 'date'),
      'description':          ('dct:description',            'text'),
      'embargoEndDate':       ('dct:available',              'date'),
      'keyword':              ('dcat:keyword',               'text'),
      'name':                 ('dct:title',                  'text'),
      'nextVersion':          ('adms:next',                  'iri'),
      'previousVersion':      ('dcat:previousVersion',       'iri'),
      'relatedLink':          ('dct:relation',               'iri'),
      'releaseNotes':         ('adms:versionNotes',          'text'),
      'sameAs':               ('owl:sameAs',                 'iri'),
      'spatial':              ('dct:spatial',                'iri'),
      'supportedSchema':      ('adms:supportedSchema',       'ref'),
      'theme':                ('dcat:theme',                 'iri'),
      'themeTaxonomy':        ('dcat:themeTaxonomy',         'iri'),
      'version':              ('dcat:version',               'plain'),
      'author':               ('dct:creator',                'agent'),
      'contributor':          ('dct:contributor',            'agent'),
      'publisher':            ('dct:publisher',              'agent'),
      'copyrightHolder':      ('dct:rightsHolder',           'agent'),
      'contactPoint':         ('dcat:contactPoint',          'contact'),
      'documentation':        ('foaf:page',                  'work'),
      'readme':               ('foaf:page',                  'work'),
      'buildInstructions':    ('foaf:page',                  'work'),
      'softwareHelp':         ('foaf:page',                  'work'),
      'citation':             ('dct:references',             'work'),
      'referencePublication': ('dct:isReferencedBy',         'work'),
      'hasPart':              ('dct:hasPart',                'ref'),
      'isPartOf':             ('dct:isPartOf',               'ref'),
      'sample':               ('adms:sample',                'ref'),
      'translation':          ('adms:translation',           'ref'),
      'softwareRequirements': ('dct:requires',               'ref'),
      'relatedSoftware':      ('dct:relation',               'ref'),
      'citeWith':             ('dct:relation',               'work'),
      'targetProduct':        ('dct:relation',               'ref'),
      'accessUrl':            ('dcat:accessURL',             'iri'),
      'downloadUrl':          ('dcat:downloadURL',           'iri'),
      'assetType':            ('dct:type',                   'assettype'),
      'interoperabilityLevel':('adms:interoperabilityLevel', 'interoperabilitylevel'),
      'representationTechnique': ('adms:representationTechnique', 'representationtechnique')
    }"/>

  <!-- Roles of the agents linked by a qualified attribution (ISO 19115, INSPIRE register) -->
  <xsl:variable name="roles" as="map(xs:string, xs:string)" select="map {
      'maintainer': 'custodian',
      'provider': 'resourceProvider' }"/>

  <!-- ADMS status -> EU Distribution Status -->
  <xsl:variable name="distribution-status" as="map(xs:string, xs:string)" select="map {
      'Completed': 'COMPLETED',
      'UnderDevelopment': 'DEVELOP',
      'Deprecated': 'DEPRECATED',
      'Withdrawn': 'WITHDRAWN' }"/>

  <!-- repostatus.org -> ADMS status (lossy) -->
  <xsl:variable name="development-status" as="map(xs:string, xs:string)" select="map {
      'concept': 'UnderDevelopment', 'wip': 'UnderDevelopment', 'suspended': 'UnderDevelopment',
      'active': 'Completed', 'inactive': 'Completed',
      'unsupported': 'Deprecated', 'moved': 'Deprecated',
      'abandoned': 'Withdrawn' }"/>

  <!-- ISO 639-1 -> EU Languages authority, for the official EU languages -->
  <xsl:variable name="eu-languages" as="map(xs:string, xs:string)" select="map {
      'bg': 'BUL', 'cs': 'CES', 'da': 'DAN', 'de': 'DEU', 'el': 'ELL', 'en': 'ENG',
      'es': 'SPA', 'et': 'EST', 'fi': 'FIN', 'fr': 'FRA', 'ga': 'GLE', 'hr': 'HRV',
      'hu': 'HUN', 'it': 'ITA', 'lt': 'LIT', 'lv': 'LAV', 'mt': 'MLT', 'nl': 'NLD',
      'pl': 'POL', 'pt': 'POR', 'ro': 'RON', 'sk': 'SLK', 'sl': 'SLV', 'sv': 'SWE' }"/>

  <xsl:template match="/">
    <rdf:RDF>
      <xsl:apply-templates select="r:registry | r:resource" mode="node"/>
      <xsl:apply-templates select="//r:record" mode="node"/>
    </rdf:RDF>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- The three levels and the record                                        -->

  <xsl:template match="r:registry" mode="node">
    <dcat:Catalog>
      <xsl:call-template name="subject"/>
      <rdf:type rdf:resource="http://www.w3.org/ns/adms#AssetRepository"/>
      <xsl:apply-templates select="* except r:resource" mode="property"/>
      <xsl:for-each select="r:resource">
        <xsl:element name="{if (f:is-service(.)) then 'dcat:service' else 'dcat:dataset'}">
          <xsl:apply-templates select="." mode="node"/>
        </xsl:element>
      </xsl:for-each>
      <xsl:for-each select="r:resource/r:record">
        <dcat:record rdf:nodeID="{f:node-id(.)}"/>
      </xsl:for-each>
    </dcat:Catalog>
  </xsl:template>

  <xsl:template match="r:resource" mode="node">
    <adms:Asset>
      <xsl:call-template name="subject"/>
      <xsl:if test="not(parent::*) or parent::r:registry">
        <rdf:type rdf:resource="http://www.w3.org/ns/dcat#{if (f:is-service(.)) then 'DataService' else 'Dataset'}"/>
      </xsl:if>
      <xsl:apply-templates select="* except (r:software, r:keywords, r:record)
                                   | r:keywords/r:keyword | r:software/*" mode="property"/>
      <!-- Status from the development status of a software -->
      <xsl:if test="empty(r:status) and r:software/r:developmentStatus = map:keys($development-status)">
        <adms:status rdf:resource="{f:concept('status', $development-status(r:software/r:developmentStatus))}"/>
      </xsl:if>
      <!-- Links that are access points -->
      <xsl:for-each select="r:archivedAt | r:software/(r:codeRepository | r:installUrl)">
        <dcat:distribution>
          <dcat:Distribution>
            <rdf:type rdf:resource="http://www.w3.org/ns/adms#AssetDistribution"/>
            <dct:title xml:lang="en">{map {
                'archivedAt': 'Archive', 'codeRepository': 'Source code repository',
                'installUrl': 'Installation' }(local-name())}</dct:title>
            <dcat:accessURL rdf:resource="{normalize-space()}"/>
          </dcat:Distribution>
        </dcat:distribution>
      </xsl:for-each>
    </adms:Asset>
  </xsl:template>

  <xsl:template match="r:distribution" mode="node">
    <dcat:Distribution>
      <xsl:call-template name="subject"/>
      <rdf:type rdf:resource="http://www.w3.org/ns/adms#AssetDistribution"/>
      <xsl:apply-templates select="*" mode="property"/>
      <xsl:if test="empty(r:accessUrl)">
        <xsl:for-each select="r:downloadUrl">
          <dcat:accessURL rdf:resource="{normalize-space()}"/>
        </xsl:for-each>
      </xsl:if>
      <xsl:if test="empty(r:license) and count(../r:license) eq 1">
        <xsl:for-each select="../r:license">
          <xsl:call-template name="license"/>
        </xsl:for-each>
      </xsl:if>
    </dcat:Distribution>
  </xsl:template>

  <xsl:template match="r:record" mode="node">
    <dcat:CatalogRecord rdf:nodeID="{f:node-id(.)}">
      <foaf:primaryTopic>
        <xsl:call-template name="reference">
          <xsl:with-param name="node" select=".."/>
        </xsl:call-template>
      </foaf:primaryTopic>
      <xsl:variable name="dates" select="sort(r:change/@date ! string())"/>
      <dct:issued rdf:datatype="{f:datatype($dates[1])}">{$dates[1]}</dct:issued>
      <dct:modified rdf:datatype="{f:datatype($dates[last()])}">{$dates[last()]}</dct:modified>
      <xsl:apply-templates select="r:language | r:license" mode="property"/>
      <xsl:for-each select="r:producer">
        <dct:creator>
          <xsl:apply-templates select="r:person | r:organization" mode="node"/>
        </dct:creator>
      </xsl:for-each>
      <xsl:for-each select="r:url">
        <foaf:page rdf:resource="{normalize-space()}"/>
      </xsl:for-each>
    </dcat:CatalogRecord>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Properties                                                              -->

  <!-- Elements handled by their node, or without a DCAT term -->
  <xsl:template match="*" mode="property"/>

  <!-- Simple properties, from the table -->
  <xsl:template match="*[map:contains($properties, local-name())]" mode="property">
    <xsl:variable name="target" select="$properties(local-name())"/>
    <xsl:element name="{$target[1]}">
      <xsl:apply-templates select="." mode="value">
        <xsl:with-param name="kind" select="$target[2]"/>
      </xsl:apply-templates>
    </xsl:element>
  </xsl:template>

  <!-- A citation given as text has no DCAT term -->
  <xsl:template match="r:citation[not(*)][not(f:is-iri(.))]" mode="property" priority="1"/>

  <!-- Literal requirements have no DCAT term -->
  <xsl:template match="r:softwareRequirements[not(*)][not(f:is-iri(.))]" mode="property" priority="1"/>

  <!-- Web pages are typed foaf:Document, the range DCAT-AP expects -->
  <xsl:template match="r:registry/r:url" mode="property">
    <foaf:homepage>
      <foaf:Document rdf:about="{normalize-space()}"/>
    </foaf:homepage>
  </xsl:template>

  <xsl:template match="r:resource/r:url" mode="property">
    <dcat:landingPage>
      <foaf:Document rdf:about="{normalize-space()}"/>
    </dcat:landingPage>
  </xsl:template>

  <xsl:template match="r:status" mode="property">
    <adms:status rdf:resource="{if (parent::r:distribution)
        then $eu-authority || 'distribution-status/' || $distribution-status(normalize-space())
        else f:concept('status', normalize-space())}"/>
  </xsl:template>

  <xsl:template match="r:language" mode="property">
    <dct:language rdf:resource="{f:language(normalize-space())}"/>
  </xsl:template>

  <xsl:template match="r:encodingFormat" mode="property">
    <dcat:mediaType rdf:resource="https://www.iana.org/assignments/media-types/{normalize-space()}"/>
  </xsl:template>

  <xsl:template match="r:fileSize" mode="property">
    <dcat:byteSize rdf:datatype="{$xsd}nonNegativeInteger">{normalize-space()}</dcat:byteSize>
  </xsl:template>

  <!-- Software version: only when the resource has no version -->
  <xsl:template match="r:softwareVersion[empty(../../r:version)]" mode="property">
    <dcat:version>{normalize-space()}</dcat:version>
  </xsl:template>

  <xsl:template match="r:isAccessibleForFree[xs:boolean(normalize-space())]" mode="property">
    <dct:accessRights rdf:resource="{$eu-authority}access-right/PUBLIC"/>
  </xsl:template>

  <!-- Identifier: a literal, or an adms:Identifier when its agency is given -->
  <xsl:template match="r:identifier" mode="property">
    <dct:identifier>{normalize-space()}</dct:identifier>
  </xsl:template>

  <xsl:template match="r:identifier[@schemaAgency]" mode="property">
    <adms:identifier>
      <adms:Identifier>
        <skos:notation>{normalize-space()}</skos:notation>
        <adms:schemaAgency>{@schemaAgency}</adms:schemaAgency>
      </adms:Identifier>
    </adms:identifier>
  </xsl:template>

  <!-- Licence: on distributions, or on a resource without distribution -->
  <xsl:template match="r:license" mode="property">
    <xsl:call-template name="license"/>
  </xsl:template>

  <xsl:template name="license">
    <dct:license>
      <xsl:apply-templates select="." mode="value">
        <xsl:with-param name="kind" select="'licence'"/>
      </xsl:apply-templates>
    </dct:license>
  </xsl:template>

  <xsl:template match="r:resource[r:distribution][count(r:license) eq 1]/r:license" mode="property"/>

  <!-- Agents with a role: qualified attribution -->
  <xsl:template match="*[local-name() = map:keys($roles)]" mode="property">
    <prov:qualifiedAttribution>
      <prov:Attribution>
        <prov:agent>
          <xsl:apply-templates select="r:person | r:organization" mode="node"/>
        </prov:agent>
        <dcat:hadRole rdf:resource="http://inspire.ec.europa.eu/metadata-codelist/ResponsiblePartyRole/{$roles(local-name())}"/>
      </prov:Attribution>
    </prov:qualifiedAttribution>
  </xsl:template>

  <!-- Affiliation of a person -->
  <xsl:template match="r:affiliation" mode="property">
    <org:memberOf>
      <xsl:apply-templates select="r:organization" mode="node"/>
    </org:memberOf>
  </xsl:template>

  <xsl:template match="r:distribution" mode="property">
    <dcat:distribution>
      <xsl:apply-templates select="." mode="node"/>
    </dcat:distribution>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Values                                                                  -->

  <xsl:template match="*" mode="value">
    <xsl:param name="kind" as="xs:string"/>
    <xsl:variable name="value" select="normalize-space()"/>
    <xsl:choose>
      <xsl:when test="$kind = 'text'">
        <xsl:variable name="lang" select="string((ancestor-or-self::*/@xml:lang)[last()])"/>
        <xsl:if test="$lang">
          <xsl:attribute name="xml:lang" select="$lang"/>
        </xsl:if>
        <xsl:value-of select="$value"/>
      </xsl:when>
      <xsl:when test="$kind = 'plain'">
        <xsl:value-of select="$value"/>
      </xsl:when>
      <xsl:when test="$kind = 'date'">
        <xsl:attribute name="rdf:datatype" select="f:datatype($value)"/>
        <xsl:value-of select="$value"/>
      </xsl:when>
      <xsl:when test="$kind = 'iri'">
        <xsl:attribute name="rdf:resource" select="$value"/>
      </xsl:when>
      <xsl:when test="$kind = ('assettype', 'interoperabilitylevel', 'representationtechnique')">
        <xsl:attribute name="rdf:resource"
          select="if (f:is-iri(.)) then $value else f:concept($kind, $value)"/>
      </xsl:when>
      <xsl:when test="$kind = 'agent'">
        <xsl:apply-templates select="r:person | r:organization" mode="node"/>
      </xsl:when>
      <xsl:when test="$kind = 'contact'">
        <vcard:Kind>
          <xsl:call-template name="subject"/>
          <xsl:for-each select="r:name">
            <vcard:fn>{normalize-space()}</vcard:fn>
          </xsl:for-each>
          <xsl:for-each select="r:email">
            <vcard:hasEmail rdf:resource="mailto:{normalize-space()}"/>
          </xsl:for-each>
          <xsl:for-each select="r:url">
            <vcard:hasURL rdf:resource="{normalize-space()}"/>
          </xsl:for-each>
        </vcard:Kind>
      </xsl:when>
      <xsl:when test="$kind = 'ref'">
        <xsl:choose>
          <xsl:when test="r:resource">
            <xsl:apply-templates select="r:resource" mode="node"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:attribute name="rdf:resource" select="$value"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <!-- Work or licence: an IRI, or a document described in place -->
      <xsl:when test="$kind = ('work', 'licence')">
        <xsl:choose>
          <xsl:when test="*">
            <xsl:element name="{if ($kind = 'licence') then 'dct:LicenseDocument' else 'foaf:Document'}">
              <xsl:call-template name="subject"/>
              <xsl:apply-templates select="*" mode="property"/>
              <xsl:for-each select="r:url">
                <foaf:page rdf:resource="{normalize-space()}"/>
              </xsl:for-each>
            </xsl:element>
          </xsl:when>
          <xsl:when test="$kind = 'work'">
            <foaf:Document rdf:about="{$value}"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:attribute name="rdf:resource" select="$value"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <!-- Agent: described, or a reference to an agent described elsewhere -->
  <xsl:template match="r:person | r:organization" mode="node">
    <xsl:choose>
      <xsl:when test="* or empty(@id)">
        <xsl:element name="{if (self::r:person) then 'foaf:Person' else 'foaf:Organization'}">
          <xsl:call-template name="subject"/>
          <xsl:for-each select="r:name">
            <foaf:name>
              <xsl:apply-templates select="." mode="value">
                <xsl:with-param name="kind" select="'text'"/>
              </xsl:apply-templates>
            </foaf:name>
          </xsl:for-each>
          <xsl:for-each select="r:givenName">
            <foaf:givenName>{normalize-space()}</foaf:givenName>
          </xsl:for-each>
          <xsl:for-each select="r:familyName">
            <foaf:familyName>{normalize-space()}</foaf:familyName>
          </xsl:for-each>
          <xsl:for-each select="r:email">
            <foaf:mbox rdf:resource="mailto:{normalize-space()}"/>
          </xsl:for-each>
          <xsl:for-each select="r:url">
            <foaf:homepage rdf:resource="{normalize-space()}"/>
          </xsl:for-each>
          <xsl:apply-templates select="r:identifier | r:sameAs | r:affiliation" mode="property"/>
        </xsl:element>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="rdf:resource" select="@id"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- A resource referred to by its id only -->
  <xsl:template match="r:resource[@id][not(*)]" mode="node" priority="2">
    <xsl:attribute name="rdf:resource" select="@id"/>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Identity of the nodes                                                   -->

  <xsl:template name="subject">
    <xsl:choose>
      <xsl:when test="@id">
        <xsl:attribute name="rdf:about" select="@id"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="rdf:nodeID" select="f:node-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="reference">
    <xsl:param name="node" as="element()"/>
    <xsl:choose>
      <xsl:when test="$node/@id">
        <xsl:attribute name="rdf:resource" select="$node/@id"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="rdf:nodeID" select="f:node-id($node)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Functions                                                               -->

  <xsl:function name="f:node-id" as="xs:string">
    <xsl:param name="node" as="element()"/>
    <xsl:sequence select="'n' || generate-id($node)"/>
  </xsl:function>

  <xsl:function name="f:is-service" as="xs:boolean">
    <xsl:param name="resource" as="element(r:resource)"/>
    <xsl:sequence select="tokenize($resource/@kind)[1] = 'webApi'"/>
  </xsl:function>

  <xsl:function name="f:is-iri" as="xs:boolean">
    <xsl:param name="value" as="xs:string"/>
    <xsl:sequence select="matches($value, '^[a-zA-Z][a-zA-Z0-9+.\-]*:\S+$')"/>
  </xsl:function>

  <!-- IRI of an ADMS concept, found by its notation in the given scheme -->
  <xsl:function name="f:concept" as="xs:string">
    <xsl:param name="scheme" as="xs:string"/>
    <xsl:param name="notation" as="xs:string"/>
    <xsl:variable name="concept" select="$adms//*[skos:notation = $notation]
        [skos:inScheme/@rdf:resource = 'http://purl.org/adms/' || $scheme || '/1.0']"/>
    <xsl:if test="empty($concept)">
      <xsl:message terminate="yes">No concept "{$notation}" in the ADMS scheme "{$scheme}".</xsl:message>
    </xsl:if>
    <xsl:sequence select="string($concept[1]/@rdf:about)"/>
  </xsl:function>

  <!-- IRI of a language: EU authority for the official EU languages, ISO 639 otherwise -->
  <xsl:function name="f:language" as="xs:string">
    <xsl:param name="tag" as="xs:string"/>
    <xsl:variable name="code" select="lower-case(substring-before($tag || '-', '-'))"/>
    <xsl:sequence select="
        if (map:contains($eu-languages, $code)) then $eu-authority || 'language/' || $eu-languages($code)
        else if (string-length($code) = 2) then 'http://id.loc.gov/vocabulary/iso639-1/' || $code
        else 'http://id.loc.gov/vocabulary/iso639-2/' || $code"/>
  </xsl:function>

  <!-- Datatype of a date: xsd:date, xsd:gYearMonth, xsd:gYear or xsd:dateTime -->
  <xsl:function name="f:datatype" as="xs:string">
    <xsl:param name="value" as="xs:string"/>
    <xsl:sequence select="$xsd || (
        if (contains($value, 'T')) then 'dateTime'
        else if (matches($value, '^\d{4}-\d{2}-\d{2}')) then 'date'
        else if (matches($value, '^\d{4}-\d{2}')) then 'gYearMonth'
        else 'gYear')"/>
  </xsl:function>

</xsl:stylesheet>
