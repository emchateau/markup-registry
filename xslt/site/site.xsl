<?xml version="1.0" encoding="UTF-8"?>
<!--
  Builds the documentation site from the repository:
    - docs/*.xhtml          documents, wrapped in the site layout
    - schema.html           schema reference, generated from schemas/registry/*.rng
    - samples.html          sample records, with their exports generated on the fly
    - crosswalk.html        docs/crosswalk-codemeta-adms.csv as a table

  Usage (from the repository root; the site is written to _site/):
    saxon -xsl:xslt/site/site.xsl -it
-->
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:h="http://www.w3.org/1999/xhtml"
  xmlns:rng="http://relaxng.org/ns/structure/1.0"
  xmlns:a="http://relaxng.org/ns/compatibility/annotations/1.0"
  xmlns:r="urn:markup-registry"
  xmlns:f="urn:markup-registry:site"
  xmlns="http://www.w3.org/1999/xhtml"
  exclude-result-prefixes="#all">

  <xsl:output name="html" method="html" html-version="5" encoding="UTF-8"/>
  <xsl:output name="text" method="text" encoding="UTF-8"/>

  <xsl:param name="out" as="xs:string" select="resolve-uri('../../_site/', static-base-uri())"/>

  <xsl:variable name="root" select="resolve-uri('../../', static-base-uri())"/>
  <xsl:variable name="docs" select="collection($root || 'docs/?select=*.xhtml')"/>
  <xsl:variable name="samples" select="collection($root || 'samples/?select=*.registry.xml')"/>
  <xsl:variable name="software-kinds" select="('software', 'application', 'webApplication', 'webApi')"/>

  <xsl:variable name="nav" as="map(xs:string, xs:string)*" select="
      map {'href': 'index.html', 'label': 'Home'},
      map {'href': 'format-rationale.html', 'label': 'Rationale'},
      map {'href': 'report-codemeta-adms-convergence.html', 'label': 'Report'},
      map {'href': 'schema.html', 'label': 'Schema'},
      map {'href': 'samples.html', 'label': 'Samples'},
      map {'href': 'crosswalk.html', 'label': 'Crosswalk'}"/>

  <xsl:template name="xsl:initial-template">
    <xsl:for-each select="$docs">
      <xsl:call-template name="write-page">
        <xsl:with-param name="name" select="f:name(.) || '.html'"/>
        <xsl:with-param name="title" select="string(h:html/h:head/h:title)"/>
        <xsl:with-param name="content">
          <xsl:apply-templates select="h:html/h:body/node()" mode="doc"/>
        </xsl:with-param>
      </xsl:call-template>
    </xsl:for-each>
    <xsl:call-template name="schema-page"/>
    <xsl:call-template name="samples-page"/>
    <xsl:call-template name="crosswalk-page"/>
    <xsl:call-template name="copy">
      <xsl:with-param name="from" select="resolve-uri('site.css', static-base-uri())"/>
      <xsl:with-param name="to" select="'site.css'"/>
    </xsl:call-template>
    <xsl:call-template name="copy">
      <xsl:with-param name="from" select="$root || 'docs/crosswalk-codemeta-adms.csv'"/>
      <xsl:with-param name="to" select="'crosswalk-codemeta-adms.csv'"/>
    </xsl:call-template>
  </xsl:template>

  <!-- Layout -->

  <xsl:template name="write-page">
    <xsl:param name="name" as="xs:string"/>
    <xsl:param name="title" as="xs:string"/>
    <xsl:param name="content" as="node()*"/>
    <xsl:result-document href="{$out || $name}" format="html">
      <html lang="en">
        <head>
          <meta charset="UTF-8"/>
          <meta name="viewport" content="width=device-width, initial-scale=1"/>
          <title>
            <xsl:value-of select="$title"/>
            <xsl:if test="$name ne 'index.html'"> — Markup registry</xsl:if>
          </title>
          <link rel="stylesheet" href="site.css"/>
        </head>
        <body>
          <header>
            <a class="site" href="index.html">Markup registry</a>
            <nav>
              <xsl:for-each select="$nav">
                <a href="{?href}">
                  <xsl:if test="?href eq $name">
                    <xsl:attribute name="aria-current" select="'page'"/>
                  </xsl:if>
                  <xsl:value-of select="?label"/>
                </a>
              </xsl:for-each>
            </nav>
          </header>
          <main>
            <xsl:sequence select="$content"/>
          </main>
          <footer>
            <p>Built with XSLT from <a href="https://github.com/emchateau/markup-registry">emchateau/markup-registry</a>.</p>
          </footer>
        </body>
      </html>
    </xsl:result-document>
  </xsl:template>

  <xsl:template name="copy">
    <xsl:param name="from" as="xs:string?"/>
    <xsl:param name="to" as="xs:string"/>
    <xsl:param name="text" as="xs:string" select="unparsed-text($from)"/>
    <xsl:result-document href="{$out || $to}" format="text">
      <xsl:value-of select="$text"/>
    </xsl:result-document>
  </xsl:template>

  <xsl:function name="f:name" as="xs:string">
    <xsl:param name="doc" as="document-node()"/>
    <xsl:sequence select="replace(tokenize(base-uri($doc), '/')[last()], '\..*$', '')"/>
  </xsl:function>

  <!-- Documents: copied, with links to other documents pointing to their pages -->

  <xsl:mode name="doc" on-no-match="shallow-copy"/>

  <xsl:template match="h:a/@href[matches(., '^[^:/]+\.xhtml(#.*)?$')]" mode="doc">
    <xsl:attribute name="href" select="replace(., '\.xhtml', '.html')"/>
  </xsl:template>

  <!-- A table of contents after the title of long documents -->
  <xsl:template match="h:h1[count(../h:h2) ge 4]" mode="doc">
    <xsl:next-match/>
    <nav class="toc">
      <h2>Contents</h2>
      <ul>
        <xsl:for-each select="../h:h2">
          <xsl:variable name="h2" select="."/>
          <li>
            <a href="#{@id}"><xsl:value-of select="."/></a>
            <xsl:variable name="h3" select="following-sibling::h:h3[preceding-sibling::h:h2[1] is $h2]"/>
            <xsl:if test="$h3">
              <ul>
                <xsl:for-each select="$h3">
                  <li><a href="#{@id}"><xsl:value-of select="."/></a></li>
                </xsl:for-each>
              </ul>
            </xsl:if>
          </li>
        </xsl:for-each>
      </ul>
    </nav>
  </xsl:template>

  <!-- Schema reference -->

  <xsl:variable name="grammar" select="doc($root || 'schemas/registry/registry.rng')"/>
  <xsl:variable name="defines" select="($grammar, doc($root || 'schemas/registry/adms-vocabularies.rng'))//rng:define"/>
  <xsl:variable name="element-defines" select="$defines[rng:element]"/>

  <!-- Defines read as a datatype, with the label shown to encoders -->
  <xsl:variable name="datatypes" as="map(xs:string, xs:string)" select="map {
      'literal': 'text',
      'langLiteral': 'text',
      'iri': 'IRI',
      'partialDate': 'date (YYYY, YYYY-MM or YYYY-MM-DD)',
      'dateOrDateTime': 'date or date-time',
      'emailAddress': 'email address'}"/>

  <!-- Value lists documented in the vocabularies section -->
  <xsl:variable name="vocabularies" select="$defines[starts-with(@name, 'adms') or @name = ('softwareKind', 'otherKind')]"/>

  <!-- Parents of each element define, by name -->
  <xsl:variable name="parents" as="map(xs:string, xs:string*)">
    <xsl:map>
      <xsl:for-each-group select="$element-defines ! (for $c in f:walk(rng:element)/self::f:child/@name return map {'child': string($c), 'parent': string(@name)})"
                          group-by="?child">
        <xsl:map-entry key="current-grouping-key()" select="distinct-values(current-group() ! ?parent)"/>
      </xsl:for-each-group>
    </xsl:map>
  </xsl:variable>

  <xsl:template name="schema-page">
    <xsl:variable name="sorted" as="element(rng:define)*">
      <xsl:perform-sort select="$element-defines">
        <xsl:sort select="lower-case(rng:element/@name)"/>
        <xsl:sort select="@name"/>
      </xsl:perform-sort>
    </xsl:variable>
    <xsl:call-template name="write-page">
      <xsl:with-param name="name" select="'schema.html'"/>
      <xsl:with-param name="title" select="'Schema reference'"/>
      <xsl:with-param name="content">
        <h1>Schema reference</h1>
        <p>Generated from <code>schemas/registry/registry.rng</code>. Namespace: <code><xsl:value-of select="$grammar/rng:grammar/@ns"/></code>. A record is a <a href="#resource"><code>resource</code></a> or a whole <a href="#registry"><code>registry</code></a>. Each element gives its definition, then the term it becomes in the CodeMeta and DCAT exports.</p>
        <nav class="index">
          <xsl:for-each select="$sorted">
            <a href="#{@name}"><xsl:value-of select="f:label(.)"/></a>
            <xsl:text> </xsl:text>
          </xsl:for-each>
        </nav>
        <h2 id="elements">Elements</h2>
        <xsl:apply-templates select="$sorted" mode="schema"/>
        <h2 id="vocabularies">Value lists</h2>
        <xsl:apply-templates select="$vocabularies" mode="vocabulary"/>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="rng:define" mode="schema">
    <xsl:variable name="doc" select="string(a:documentation)"/>
    <xsl:variable name="facts" select="f:walk(rng:element)"/>
    <section class="element" id="{@name}">
      <h3><code><xsl:value-of select="f:label(.)"/></code></h3>
      <p><xsl:value-of select="substring-before($doc, ' CodeMeta: ')"/></p>
      <dl>
        <dt>CodeMeta</dt>
        <dd><xsl:value-of select="substring-before(substring-after($doc, ' CodeMeta: '), ' DCAT: ')"/></dd>
        <dt>DCAT</dt>
        <dd><xsl:value-of select="substring-after($doc, ' DCAT: ')"/></dd>
        <xsl:if test="$facts/self::f:attr">
          <dt>Attributes</dt>
          <dd>
            <ul>
              <xsl:for-each-group select="$facts/self::f:attr" group-by="@name">
                <li>
                  <code><xsl:value-of select="@name"/></code>
                  <xsl:if test="string(@doc)"> — <xsl:value-of select="@doc"/></xsl:if>
                  <xsl:if test="current-group()/f:value">
                    <xsl:text> Values: </xsl:text>
                    <xsl:for-each select="distinct-values(current-group()/f:value)">
                      <code><xsl:value-of select="."/></code>
                      <xsl:if test="position() ne last()">, </xsl:if>
                    </xsl:for-each>
                    <xsl:text>.</xsl:text>
                  </xsl:if>
                </li>
              </xsl:for-each-group>
            </ul>
          </dd>
        </xsl:if>
        <xsl:if test="$facts/(self::f:text, self::f:value, self::f:vocabulary)">
          <dt>Value</dt>
          <dd>
            <xsl:for-each select="distinct-values($facts/self::f:text)">
              <span><xsl:value-of select="."/></span>
              <xsl:if test="position() ne last()"> or </xsl:if>
            </xsl:for-each>
            <xsl:for-each select="distinct-values($facts/self::f:vocabulary/@name)">
              <xsl:if test="position() gt 1 or $facts/self::f:text"> or </xsl:if>
              <xsl:text>a value from </xsl:text>
              <a href="#{.}"><xsl:value-of select="."/></a>
            </xsl:for-each>
            <xsl:if test="$facts/self::f:value">
              <xsl:if test="$facts/(self::f:text, self::f:vocabulary)"> or </xsl:if>
              <xsl:for-each select="$facts/self::f:value">
                <code><xsl:value-of select="."/></code>
                <xsl:if test="position() ne last()">, </xsl:if>
              </xsl:for-each>
            </xsl:if>
          </dd>
        </xsl:if>
        <xsl:if test="$facts/self::f:child">
          <dt>Contains</dt>
          <dd><xsl:sequence select="f:links(distinct-values($facts/self::f:child/@name))"/></dd>
        </xsl:if>
        <xsl:if test="exists($parents(@name))">
          <dt>Used in</dt>
          <dd><xsl:sequence select="f:links($parents(@name))"/></dd>
        </xsl:if>
      </dl>
    </section>
  </xsl:template>

  <xsl:template match="rng:define" mode="vocabulary">
    <section class="vocabulary" id="{@name}">
      <h3><xsl:value-of select="@name"/></h3>
      <xsl:if test="a:documentation">
        <p><a href="{a:documentation}"><xsl:value-of select="a:documentation"/></a></p>
      </xsl:if>
      <table>
        <thead><tr><th>Value</th><th>Definition</th></tr></thead>
        <tbody>
          <xsl:for-each select="rng:choice/rng:value">
            <tr>
              <td><code><xsl:value-of select="."/></code></td>
              <td><xsl:value-of select="following-sibling::*[1]/self::a:documentation"/></td>
            </tr>
          </xsl:for-each>
        </tbody>
      </table>
    </section>
  </xsl:template>

  <!-- Element name, with the context when two defines declare the same element -->
  <xsl:function name="f:label" as="xs:string">
    <xsl:param name="define" as="element(rng:define)"/>
    <xsl:variable name="name" select="string($define/rng:element/@name)"/>
    <xsl:sequence select="if ($define/@name eq $name) then $name else $name || ' (' || replace($define/@name, '^(record).*', '$1') || ')'"/>
  </xsl:function>

  <xsl:function name="f:links" as="node()*">
    <xsl:param name="names" as="xs:string*"/>
    <xsl:for-each select="sort($names, (), function ($n) {lower-case(f:label($element-defines[@name eq $n]))})">
      <a href="#{.}"><code><xsl:value-of select="f:label($element-defines[@name eq current()])"/></code></a>
      <xsl:if test="position() ne last()">, </xsl:if>
    </xsl:for-each>
  </xsl:function>

  <!--
    What a content model allows, as facts: f:child (an element define), f:attr (with its
    values), f:text (a datatype label), f:value (a literal value), f:vocabulary (a value list).
    References are followed, except to elements, datatypes and value lists.
  -->
  <xsl:function name="f:walk" as="element()*">
    <xsl:param name="pattern" as="element()"/>
    <xsl:apply-templates select="$pattern/*" mode="walk"/>
  </xsl:function>

  <xsl:mode name="walk" on-no-match="shallow-skip"/>

  <xsl:template match="a:documentation" mode="walk"/>

  <xsl:template match="rng:ref" mode="walk">
    <xsl:variable name="define" select="$defines[@name eq current()/@name]"/>
    <xsl:choose>
      <xsl:when test="$define/rng:element"><f:child name="{@name}"/></xsl:when>
      <xsl:when test="map:contains($datatypes, @name)"><f:text><xsl:value-of select="$datatypes(@name)"/></f:text></xsl:when>
      <xsl:when test="$define intersect $vocabularies"><f:vocabulary name="{@name}"/></xsl:when>
      <xsl:otherwise><xsl:apply-templates select="$define/*" mode="walk"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="rng:attribute" mode="walk">
    <f:attr name="{@name}" doc="{(a:documentation, parent::rng:define/a:documentation)[1]}">
      <xsl:for-each select="for $v in f:walk(.)/self::f:vocabulary return $defines[@name eq $v/@name]/rng:choice/rng:value">
        <f:value><xsl:value-of select="."/></f:value>
      </xsl:for-each>
    </f:attr>
  </xsl:template>

  <xsl:template match="rng:data" mode="walk">
    <f:text><xsl:value-of select="@type"/></f:text>
  </xsl:template>

  <xsl:template match="rng:value[string()]" mode="walk">
    <f:value><xsl:value-of select="."/></f:value>
  </xsl:template>

  <!-- Sample records and their exports -->

  <xsl:template name="samples-page">
    <xsl:for-each select="$samples">
      <xsl:variable name="base" select="'samples/' || f:name(.)"/>
      <xsl:call-template name="copy">
        <xsl:with-param name="from" select="base-uri(.)"/>
        <xsl:with-param name="to" select="$base || '.xml'"/>
      </xsl:call-template>
      <xsl:call-template name="copy">
        <xsl:with-param name="to" select="$base || '.rdf'"/>
        <xsl:with-param name="text" select="f:export(., 'registry2dcat.xsl')"/>
      </xsl:call-template>
      <xsl:if test="f:is-software(.)">
        <xsl:call-template name="copy">
          <xsl:with-param name="to" select="$base || '.codemeta.json'"/>
          <xsl:with-param name="text" select="f:export(., 'registry2codemeta.xsl')"/>
        </xsl:call-template>
      </xsl:if>
    </xsl:for-each>
    <xsl:call-template name="write-page">
      <xsl:with-param name="name" select="'samples.html'"/>
      <xsl:with-param name="title" select="'Sample records'"/>
      <xsl:with-param name="content">
        <h1>Sample records</h1>
        <p>Each record below is exported when the site is built, with <code>xslt/registry2dcat.xsl</code> and, for software, <code>xslt/registry2codemeta.xsl</code>.</p>
        <xsl:for-each select="$samples">
          <xsl:variable name="base" select="'samples/' || f:name(.)"/>
          <section class="sample" id="{f:name(.)}">
            <h2><xsl:value-of select="r:resource/r:name[1]"/></h2>
            <p>
              <a href="{$base}.xml">Record (XML)</a>
              <xsl:text> · </xsl:text>
              <a href="{$base}.rdf">ADMS / DCAT-AP (RDF/XML)</a>
              <xsl:if test="f:is-software(.)">
                <xsl:text> · </xsl:text>
                <a href="{$base}.codemeta.json">CodeMeta (JSON-LD)</a>
              </xsl:if>
            </p>
            <pre><code><xsl:value-of select="unparsed-text(base-uri(.))"/></code></pre>
          </section>
        </xsl:for-each>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <xsl:function name="f:is-software" as="xs:boolean">
    <xsl:param name="record" as="document-node()"/>
    <xsl:sequence select="tokenize($record/r:resource/@kind) = $software-kinds"/>
  </xsl:function>

  <xsl:function name="f:export" as="xs:string">
    <xsl:param name="record" as="document-node()"/>
    <xsl:param name="stylesheet" as="xs:string"/>
    <xsl:sequence select="transform(map {
        'stylesheet-location': $root || 'xslt/' || $stylesheet,
        'source-node': $record,
        'delivery-format': 'serialized'})?output"/>
  </xsl:function>

  <!-- Crosswalk -->

  <xsl:template name="crosswalk-page">
    <xsl:variable name="rows" select="unparsed-text-lines($root || 'docs/crosswalk-codemeta-adms.csv')[normalize-space()]"/>
    <xsl:call-template name="write-page">
      <xsl:with-param name="name" select="'crosswalk.html'"/>
      <xsl:with-param name="title" select="'Crosswalk'"/>
      <xsl:with-param name="content">
        <h1>Crosswalk</h1>
        <p>CodeMeta 4.0, ADMS 2 / DCAT 3, DCAT-AP 3.0.1 and ADMS 1.01 XML, term by term (<a href="crosswalk-codemeta-adms.csv">CSV</a>).</p>
        <div class="wide">
          <table>
            <thead>
              <tr><xsl:for-each select="f:csv($rows[1])"><th><xsl:value-of select="."/></th></xsl:for-each></tr>
            </thead>
            <tbody>
              <xsl:for-each select="$rows[position() gt 1]">
                <tr><xsl:for-each select="f:csv(.)"><td><xsl:value-of select="."/></td></xsl:for-each></tr>
              </xsl:for-each>
            </tbody>
          </table>
        </div>
      </xsl:with-param>
    </xsl:call-template>
  </xsl:template>

  <!-- Fields of a CSV line; quoted fields may contain commas and doubled quotes -->
  <xsl:function name="f:csv" as="xs:string*">
    <xsl:param name="line" as="xs:string"/>
    <xsl:analyze-string select="$line || ','" regex="(&quot;([^&quot;]|&quot;&quot;)*&quot;|[^,&quot;]*),">
      <xsl:matching-substring>
        <xsl:sequence select="replace(replace(regex-group(1), '^&quot;|&quot;$', ''), '&quot;&quot;', '&quot;')"/>
      </xsl:matching-substring>
    </xsl:analyze-string>
  </xsl:function>
</xsl:stylesheet>
