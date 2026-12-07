<?xml version="1.0" encoding="UTF-8"?>
<!--
  Conversion d'une notice CodeMeta 4.0 XML (codemeta.rnc) en codemeta.json (JSON-LD compacté).
  Usage : java -jar saxon-he.jar -xsl:codemeta2json.xsl -s:notice.xml -o:codemeta.json
-->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:cm="urn:markup-registry:codemeta:4.0"
  xmlns="http://www.w3.org/2005/xpath-functions"
  exclude-result-prefixes="#all"
  expand-text="yes">

  <xsl:output method="text" encoding="UTF-8"/>

  <!-- Types définis dans le contexte CodeMeta 4.0 ; les autres sont préfixés par « schema: ». -->
  <xsl:variable name="context-types" as="xs:string*"
    select="'ContactPoint', 'DefinedTerm', 'Organization', 'Person', 'Review', 'Role',
            'SoftwareApplication', 'SoftwareSourceCode', 'WebAPI', 'WebApplication'"/>

  <!-- Propriétés déclarées avec "@container": "@list" : toujours sérialisées en tableau. -->
  <xsl:variable name="list-props" as="xs:string*" select="'author', 'contributor'"/>

  <!-- Propriétés de texte en langue naturelle (langLiteral dans codemeta.rnc). -->
  <xsl:variable name="lang-props" as="xs:string*"
    select="'address', 'alternateName', 'applicationCategory', 'applicationSubCategory',
            'citation', 'contactType', 'creditText', 'description', 'familyName',
            'featureList', 'givenName', 'keywords', 'name', 'permissions', 'releaseNotes',
            'reviewAspect', 'reviewBody'"/>

  <xsl:template match="/">
    <xsl:variable name="json" as="element()">
      <map>
        <string key="@context">https://w3id.org/codemeta/4.0</string>
        <xsl:apply-templates select="*" mode="node-body"/>
      </map>
    </xsl:variable>
    <xsl:value-of select="cm:unescape-solidus(xml-to-json($json, map { 'indent': true() }))"/>
  </xsl:template>

  <!--
    xml-to-json écrit « / » sous la forme « \/ » : on rétablit « / » pour la lisibilité.
    Le découpage par paires d'échappement (\\, \", \/…) évite de toucher à « \\ ».
  -->
  <xsl:function name="cm:unescape-solidus" as="xs:string">
    <xsl:param name="json" as="xs:string"/>
    <xsl:sequence select="string-join(analyze-string($json, '\\.')/*
                            ! (if (. = '\/') then '/' else string()))"/>
  </xsl:function>

  <!-- Nœud typé : @type, @id puis propriétés regroupées par nom dans l'ordre du document. -->
  <xsl:template match="*" mode="node">
    <map>
      <xsl:apply-templates select="." mode="node-body"/>
    </map>
  </xsl:template>

  <xsl:template match="*" mode="node-body">
    <xsl:variable name="type" select="if (local-name() = $context-types) then local-name()
                                      else 'schema:' || local-name()"/>
    <xsl:choose>
      <xsl:when test="@type">
        <array key="@type">
          <xsl:for-each select="$type, tokenize(@type)">
            <string>{.}</string>
          </xsl:for-each>
        </array>
      </xsl:when>
      <xsl:otherwise>
        <string key="@type">{$type}</string>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="@id">
      <string key="@id">{@id}</string>
    </xsl:if>
    <xsl:for-each-group select="*" group-by="local-name()">
      <xsl:variable name="key" select="cm:key(current-grouping-key(), ..)"/>
      <xsl:choose>
        <xsl:when test="count(current-group()) gt 1 or $key = $list-props">
          <array key="{$key}">
            <xsl:apply-templates select="current-group()" mode="value"/>
          </array>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates select="current-group()" mode="value">
            <xsl:with-param name="key" select="$key"/>
          </xsl:apply-templates>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each-group>
  </xsl:template>

  <!-- Valeur d'une propriété : nœud imbriqué, référence d'un rôle, booléen, nombre ou chaîne. -->
  <xsl:template match="*[*]" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <map>
      <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
      <xsl:apply-templates select="*" mode="node-body"/>
    </map>
  </xsl:template>

  <xsl:template match="cm:Role/(cm:author | cm:contributor | cm:maintainer)" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <map>
      <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
      <string key="@id">{normalize-space()}</string>
    </map>
  </xsl:template>

  <!-- Texte étiqueté : la langue effective est celle du plus proche xml:lang (hérité). -->
  <xsl:template match="*[local-name() = $lang-props][not(*)]" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <xsl:variable name="lang" select="string((ancestor-or-self::*/@xml:lang)[last()])"/>
    <xsl:choose>
      <xsl:when test="$lang">
        <map>
          <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
          <string key="@value">{.}</string>
          <string key="@language">{$lang}</string>
        </map>
      </xsl:when>
      <xsl:otherwise>
        <xsl:next-match>
          <xsl:with-param name="key" select="$key"/>
        </xsl:next-match>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="cm:isAccessibleForFree" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <boolean>
      <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
      <xsl:value-of select="xs:boolean(normalize-space())"/>
    </boolean>
  </xsl:template>

  <xsl:template match="cm:copyrightYear" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <number>
      <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
      <xsl:value-of select="xs:integer(normalize-space())"/>
    </number>
  </xsl:template>

  <xsl:template match="*" mode="value">
    <xsl:param name="key" as="xs:string?"/>
    <string>
      <xsl:if test="$key"><xsl:attribute name="key" select="$key"/></xsl:if>
      <xsl:value-of select="."/>
    </string>
  </xsl:template>

  <!--
    Clé JSON d'une propriété. Dans un Role, author et contributor sont écrits
    « schema:author » / « schema:contributor » pour échapper au conteneur @list
    du contexte, comme le recommande la documentation CodeMeta.
  -->
  <xsl:function name="cm:key" as="xs:string">
    <xsl:param name="name" as="xs:string"/>
    <xsl:param name="parent" as="element()"/>
    <xsl:sequence select="if ($parent/self::cm:Role and $name = $list-props)
                          then 'schema:' || $name else $name"/>
  </xsl:function>

</xsl:stylesheet>
