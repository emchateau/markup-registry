<?xml version="1.0" encoding="UTF-8"?>
<!--
  Export of a registry record (schemas/registry/registry.rng) to codemeta.json
  (CodeMeta 4.0, compacted JSON-LD).

  Input: a resource element whose kind includes a software kind (software,
  application, webApplication, webApi).

  Flattening:
    - the properties of the software element are written on the software node;
    - the distributions are merged into the software node: downloadUrl, encodingFormat,
      fileSize, and their licences when the resource has none;
    - author, contributor and maintainer with a role attribute add a Role node, which
      refers to the agent by its id;
    - values without a CodeMeta term are left out: assetType, status,
      interoperabilityLevel, language, theme, conformsTo, version links, sample,
      translation, accessUrl, representationTechnique, record, and the schemaAgency
      of an identifier.

  Usage:
    saxon -s:record.xml -xsl:xslt/registry2codemeta.xsl -o:codemeta.json
-->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:r="urn:markup-registry"
  xmlns:f="urn:markup-registry:functions"
  xmlns="http://www.w3.org/2005/xpath-functions"
  exclude-result-prefixes="#all"
  expand-text="yes">

  <xsl:output method="text" encoding="UTF-8"/>

  <!-- CodeMeta @type of each software kind -->
  <xsl:variable name="software-types" as="map(xs:string, xs:string)" select="map {
      'software': 'SoftwareSourceCode',
      'application': 'SoftwareApplication',
      'webApplication': 'WebApplication',
      'webApi': 'WebAPI' }"/>

  <!-- Properties declared with "@container": "@list": always written as arrays -->
  <xsl:variable name="list-props" as="xs:string*" select="'author', 'contributor'"/>

  <!-- Natural-language text properties, which carry the inherited xml:lang -->
  <xsl:variable name="lang-props" as="xs:string*"
    select="'address', 'alternateName', 'applicationCategory', 'applicationSubCategory',
            'citation', 'contactType', 'creditText', 'description', 'familyName',
            'featureList', 'givenName', 'keyword', 'name', 'permissions', 'releaseNotes',
            'reviewAspect', 'reviewBody'"/>

  <!-- Elements without a CodeMeta term -->
  <xsl:variable name="skipped" as="xs:string*"
    select="'assetType', 'status', 'interoperabilityLevel', 'language', 'theme',
            'conformsTo', 'previousVersion', 'nextVersion', 'currentVersion', 'sample',
            'translation', 'accessUrl', 'representationTechnique', 'record'"/>

  <!-- Type of a value described in place, by property -->
  <xsl:variable name="value-types" as="map(xs:string, xs:string)" select="map {
      'contactPoint': 'ContactPoint',
      'review': 'Review',
      'funding': 'schema:Grant',
      'programmingLanguage': 'schema:ComputerLanguage',
      'supportingData': 'schema:DataFeed',
      'referencePublication': 'schema:ScholarlyArticle',
      'citeWith': 'schema:ScholarlyArticle' }"/>

  <xsl:template match="/">
    <xsl:if test="not(r:resource[exists(f:software-kinds(.))])">
      <xsl:message terminate="yes">The input must be a resource of a software kind
        (software, application, webApplication or webApi).</xsl:message>
    </xsl:if>
    <xsl:variable name="json" as="element()">
      <map>
        <string key="@context">https://w3id.org/codemeta/4.0</string>
        <xsl:apply-templates select="r:resource" mode="node-body"/>
      </map>
    </xsl:variable>
    <xsl:value-of select="f:unescape-solidus(xml-to-json($json, map { 'indent': true() }))"/>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Nodes                                                                   -->

  <!-- Resource: @type from kind, @id, then its properties, software block and distributions -->
  <xsl:template match="r:resource" mode="node-body">
    <xsl:variable name="types" select="f:software-kinds(.) ! $software-types(.)"/>
    <xsl:call-template name="type">
      <xsl:with-param name="types" select="if (exists($types)) then $types else 'schema:CreativeWork'"/>
    </xsl:call-template>
    <xsl:apply-templates select="@id"/>
    <xsl:call-template name="properties">
      <xsl:with-param name="props" as="element()*">
        <xsl:apply-templates select="* except (r:software, r:distribution, r:keywords)
                                     | r:software/* | r:keywords/r:keyword" mode="prop"/>
        <xsl:apply-templates select="r:distribution/(r:downloadUrl | r:encodingFormat | r:fileSize)" mode="prop"/>
        <xsl:if test="empty(r:license)">
          <xsl:apply-templates select="r:distribution/r:license" mode="prop"/>
        </xsl:if>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <!-- Agent -->
  <xsl:template match="r:person | r:organization" mode="node-body">
    <xsl:call-template name="type">
      <xsl:with-param name="types" select="if (self::r:person) then 'Person' else 'Organization'"/>
    </xsl:call-template>
    <xsl:apply-templates select="@id"/>
    <xsl:call-template name="properties">
      <xsl:with-param name="props" as="element()*">
        <xsl:apply-templates select="*" mode="prop"/>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <!-- Value described in place: the property element itself is the node -->
  <xsl:template match="*" mode="node-body">
    <xsl:call-template name="type">
      <xsl:with-param name="types" select="($value-types(local-name()), 'schema:CreativeWork')[1]"/>
    </xsl:call-template>
    <xsl:apply-templates select="@id"/>
    <xsl:call-template name="properties">
      <xsl:with-param name="props" as="element()*">
        <xsl:apply-templates select="*" mode="prop"/>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="@id">
    <string key="@id">{.}</string>
  </xsl:template>

  <xsl:template name="type">
    <xsl:param name="types" as="xs:string+"/>
    <xsl:choose>
      <xsl:when test="count($types) gt 1">
        <array key="@type">
          <xsl:for-each select="$types"><string>{.}</string></xsl:for-each>
        </array>
      </xsl:when>
      <xsl:otherwise>
        <string key="@type">{$types}</string>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    Writes the properties: each prop element holds one JSON value under a key;
    values with the same key become an array, in document order.
  -->
  <xsl:template name="properties">
    <xsl:param name="props" as="element()*"/>
    <xsl:for-each-group select="$props" group-by="@key">
      <xsl:choose>
        <xsl:when test="count(current-group()) gt 1 or current-grouping-key() = $list-props">
          <array key="{current-grouping-key()}">
            <xsl:sequence select="current-group()/*"/>
          </array>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="current-group()/*">
            <xsl:copy>
              <xsl:attribute name="key" select="current-grouping-key()"/>
              <xsl:sequence select="@*, node()"/>
            </xsl:copy>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each-group>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Properties: <f:prop key="…">JSON value</f:prop>                          -->

  <xsl:template match="*[local-name() = $skipped]" mode="prop"/>

  <xsl:template match="*" mode="prop">
    <f:prop key="{local-name()}">
      <xsl:apply-templates select="." mode="value"/>
    </f:prop>
  </xsl:template>

  <xsl:template match="r:keyword" mode="prop">
    <f:prop key="keywords">
      <xsl:apply-templates select="." mode="value"/>
    </f:prop>
  </xsl:template>

  <!--
    Author, contributor or maintainer with a role: the agent, then a Role node that
    refers to it. Inside a Role, author and contributor are written schema:author and
    schema:contributor, to escape the @list container of the context.
  -->
  <xsl:template match="(r:author | r:contributor | r:maintainer)[@role | @startDate | @endDate]" mode="prop">
    <xsl:variable name="agent" select="r:person | r:organization"/>
    <xsl:next-match/>
    <xsl:choose>
      <xsl:when test="$agent/@id">
        <f:prop key="{local-name()}">
          <map>
            <string key="@type">Role</string>
            <map key="{if (local-name() = $list-props) then 'schema:' || local-name() else local-name()}">
              <string key="@id">{$agent/@id}</string>
            </map>
            <xsl:if test="@role"><string key="roleName">{@role}</string></xsl:if>
            <xsl:if test="@startDate"><string key="startDate">{@startDate}</string></xsl:if>
            <xsl:if test="@endDate"><string key="endDate">{@endDate}</string></xsl:if>
          </map>
        </f:prop>
      </xsl:when>
      <xsl:otherwise>
        <xsl:message>The role of <xsl:value-of select="local-name()"/>
          "<xsl:value-of select="$agent/r:name[1]"/>" is left out: a Role needs the id of the agent.</xsl:message>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Values                                                                  -->

  <!-- Agent wrapper: the agent node -->
  <xsl:template match="*[r:person | r:organization]" mode="value" priority="2">
    <xsl:apply-templates select="r:person | r:organization" mode="value"/>
  </xsl:template>

  <!-- Nested resource -->
  <xsl:template match="*[r:resource]" mode="value" priority="2">
    <xsl:apply-templates select="r:resource" mode="value"/>
  </xsl:template>

  <!-- Node: an agent, a resource or a value described in place -->
  <xsl:template match="r:person | r:organization | r:resource | *[*]" mode="value">
    <map>
      <xsl:apply-templates select="." mode="node-body"/>
    </map>
  </xsl:template>

  <!-- Text with a language tag: the nearest xml:lang -->
  <xsl:template match="*[local-name() = $lang-props][not(*)]" mode="value" priority="1">
    <xsl:variable name="lang" select="string((ancestor-or-self::*/@xml:lang)[last()])"/>
    <xsl:choose>
      <xsl:when test="$lang">
        <map>
          <string key="@value">{.}</string>
          <string key="@language">{$lang}</string>
        </map>
      </xsl:when>
      <xsl:otherwise>
        <xsl:next-match/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="r:isAccessibleForFree" mode="value">
    <boolean>{xs:boolean(normalize-space())}</boolean>
  </xsl:template>

  <xsl:template match="r:copyrightYear" mode="value">
    <number>{xs:integer(normalize-space())}</number>
  </xsl:template>

  <xsl:template match="*" mode="value">
    <string>{normalize-space()}</string>
  </xsl:template>

  <!-- ===================================================================== -->
  <!-- Functions                                                               -->

  <!-- Software kinds of a resource, in the order of its kind attribute -->
  <xsl:function name="f:software-kinds" as="xs:string*">
    <xsl:param name="resource" as="element(r:resource)"/>
    <xsl:sequence select="tokenize($resource/@kind)[. = map:keys($software-types)]"
      xmlns:map="http://www.w3.org/2005/xpath-functions/map"/>
  </xsl:function>

  <!--
    xml-to-json writes "/" as "\/": restore "/" for readability. Splitting on escape
    pairs (\\, \", \/…) leaves "\\" untouched.
  -->
  <xsl:function name="f:unescape-solidus" as="xs:string">
    <xsl:param name="json" as="xs:string"/>
    <xsl:sequence select="string-join(analyze-string($json, '\\.')/*
                            ! (if (. = '\/') then '/' else string()))"/>
  </xsl:function>

</xsl:stylesheet>
