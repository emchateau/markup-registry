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

  <xsl:output name="html" method="html" html-version="5" encoding="UTF-8" include-content-type="no"/>
  <xsl:output name="text" method="text" encoding="UTF-8"/>

  <xsl:param name="out" as="xs:string" select="resolve-uri('../../_site/', static-base-uri())"/>

  <xsl:variable name="root" select="resolve-uri('../../', static-base-uri())"/>
  <xsl:variable name="build-time" select="adjust-dateTime-to-timezone(current-dateTime(), xs:dayTimeDuration('PT0H'))"/>
  <xsl:variable name="docs" select="collection($root || 'docs/?select=*.xhtml')"/>
  <xsl:variable name="samples" select="collection($root || 'samples/?select=*.registry.xml')"/>
  <xsl:variable name="software-kinds" select="('software', 'application', 'webApplication', 'webApi')"/>

  <xsl:variable name="repository" select="'https://github.com/emchateau/markup-registry'"/>

  <!-- Latest released version, from the first version heading of the CHANGELOG -->
  <xsl:variable name="version" select="replace(unparsed-text-lines($root || 'CHANGELOG.md')[matches(., '^## \[\d')][1], '^## \[([^\]]+)\].*$', '$1')"/>

  <xsl:variable name="project-links" as="map(xs:string, xs:string)*" select="
      map {'href': $repository, 'label': 'Source repository'},
      map {'href': $repository || '/releases', 'label': 'Releases'},
      map {'href': $repository || '/blob/main/CHANGELOG.md', 'label': 'Changelog'},
      map {'href': $repository || '/blob/main/ROADMAP.md', 'label': 'Roadmap'},
      map {'href': $repository || '/issues', 'label': 'Issues'}"/>

  <xsl:variable name="nav" as="map(xs:string, xs:string)*" select="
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
    <xsl:for-each select="('site', 'tokens', 'base', 'layout', 'site-header', 'report-header', 'toc', 'tables', 'site-footer', 'schema')">
      <xsl:call-template name="copy">
        <xsl:with-param name="from" select="resolve-uri('css/' || . || '.css', static-base-uri())"/>
        <xsl:with-param name="to" select="'css/' || . || '.css'"/>
      </xsl:call-template>
    </xsl:for-each>
    <xsl:call-template name="copy">
      <xsl:with-param name="from" select="resolve-uri('js/theme.js', static-base-uri())"/>
      <xsl:with-param name="to" select="'js/theme.js'"/>
    </xsl:call-template>
    <xsl:call-template name="copy">
      <xsl:with-param name="from" select="$root || 'docs/crosswalk-codemeta-adms.csv'"/>
      <xsl:with-param name="to" select="'crosswalk-codemeta-adms.csv'"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    Layout, with the markup of the Template CSS library: site header, then a report
    grid with the title, a table of contents for long pages, and the text.
  -->

  <xsl:template name="write-page">
    <xsl:param name="name" as="xs:string"/>
    <xsl:param name="title" as="xs:string"/>
    <xsl:param name="content" as="document-node()"/>
    <xsl:variable name="h1" select="$content/h:h1[1]"/>
    <xsl:result-document href="{$out || $name}" format="html">
      <html lang="en">
        <head>
          <meta charset="UTF-8"/>
          <meta name="viewport" content="width=device-width, initial-scale=1"/>
          <meta name="description" content="{f:description($content)}"/>
          <title>
            <xsl:value-of select="$title"/>
            <xsl:if test="$name ne 'index.html'"> — Markup registry</xsl:if>
          </title>
          <script src="js/theme.js"></script>
          <link rel="stylesheet" href="css/site.css"/>
        </head>
        <body>
          <a class="skip" href="#main">Skip to content</a>
          <header class="site-header">
            <a class="site-name" href="index.html">
              <xsl:if test="$name eq 'index.html'">
                <xsl:attribute name="aria-current" select="'page'"/>
              </xsl:if>
              <xsl:text>Markup registry</xsl:text>
            </a>
            <nav aria-label="Site">
              <ul>
                <xsl:for-each select="$nav">
                  <li>
                    <a href="{?href}">
                      <xsl:if test="?href eq $name">
                        <xsl:attribute name="aria-current" select="'page'"/>
                      </xsl:if>
                      <xsl:value-of select="?label"/>
                    </a>
                  </li>
                </xsl:for-each>
                <!-- Contrast icon: a half-filled disc; its filled half turns over in dark mode -->
                <li hidden="">
                  <button type="button" class="theme-toggle" aria-pressed="false" aria-label="Dark theme" title="Dark theme">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" aria-hidden="true" focusable="false">
                      <circle cx="10" cy="10" r="8" fill="none" stroke="currentColor" stroke-width="2"/>
                      <path d="M10 2a8 8 0 0 1 0 16z" fill="currentColor"/>
                    </svg>
                  </button>
                </li>
              </ul>
            </nav>
          </header>
          <main id="main" class="report">
            <header class="report-header">
              <xsl:sequence select="$h1"/>
            </header>
            <xsl:choose>
              <!--
                Long page: what precedes the first section goes in a lead block, so that
                the table of contents starts level with the first section.
              -->
              <xsl:when test="count($content/h:h2) ge 4">
                <xsl:variable name="first-h2" select="$content/h:h2[1]"/>
                <xsl:variable name="lead" select="$first-h2/preceding-sibling::node() except $h1"/>
                <xsl:if test="$lead/self::*">
                  <div class="report-lead">
                    <xsl:sequence select="$lead"/>
                  </div>
                </xsl:if>
                <xsl:call-template name="toc">
                  <xsl:with-param name="headings" select="$content/(h:h2, h:h3)"/>
                </xsl:call-template>
                <div class="report-text">
                  <xsl:sequence select="$first-h2, $first-h2/following-sibling::node()"/>
                </div>
              </xsl:when>
              <xsl:otherwise>
                <div class="report-text">
                  <xsl:sequence select="$content/node() except $h1"/>
                </div>
              </xsl:otherwise>
            </xsl:choose>
          </main>
          <footer class="site-footer">
            <div class="site-footer-about">
              <p class="site-name">Markup registry</p>
              <p>An XML format for a curated registry of markup languages, standards and software.</p>
            </div>
            <nav aria-label="Project">
              <ul>
                <xsl:for-each select="$project-links">
                  <li><a href="{?href}"><xsl:value-of select="?label"/></a></li>
                </xsl:for-each>
              </ul>
            </nav>
            <p class="site-footer-build">
              <xsl:text>Version </xsl:text>
              <xsl:value-of select="$version"/>
              <xsl:text>. Built with XSLT on </xsl:text>
              <time datetime="{format-dateTime($build-time, '[Y0001]-[M01]-[D01]T[H01]:[m01]Z')}">
                <xsl:value-of select="format-dateTime($build-time, '[D] [MNn] [Y], [H01]:[m01] UTC', 'en', (), ())"/>
              </time>
              <xsl:text>.</xsl:text>
            </p>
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

  <!-- Page description: the first paragraph, cut at a word before 160 characters -->
  <xsl:function name="f:description" as="xs:string">
    <xsl:param name="content" as="node()*"/>
    <xsl:variable name="text" select="normalize-space(($content/descendant-or-self::h:p)[1])"/>
    <xsl:sequence select="if (string-length($text) le 160) then $text
                          else replace(substring($text, 1, 157), '\s+\S*$', '') || '…'"/>
  </xsl:function>

  <!-- Documents: copied, with links to other documents pointing to their pages -->

  <xsl:mode name="doc" on-no-match="shallow-copy"/>

  <xsl:template match="h:a/@href[matches(., '^[^:/]+\.xhtml(#.*)?$')]" mode="doc">
    <xsl:attribute name="href" select="replace(., '\.xhtml', '.html')"/>
  </xsl:template>

  <!-- Column headers, and code blocks reachable with the keyboard when they scroll -->
  <xsl:template match="h:thead/h:tr/h:th[not(@scope)]" mode="doc">
    <th scope="col"><xsl:apply-templates select="@*, node()" mode="doc"/></th>
  </xsl:template>

  <xsl:template match="h:table" mode="doc">
    <div class="table-scroll" role="region" tabindex="0"
         aria-label="Table: {preceding-sibling::*[matches(local-name(), '^h[1-6]$')][1]}">
      <xsl:next-match/>
    </div>
  </xsl:template>

  <xsl:template match="h:pre[not(@tabindex)]" mode="doc">
    <pre tabindex="0"><xsl:apply-templates select="@*, node()" mode="doc"/></pre>
  </xsl:template>

  <!-- Table of contents: the h2 headings, with their h3 headings -->
  <xsl:template name="toc">
    <xsl:param name="headings" as="element()*"/>
    <nav class="toc" aria-labelledby="toc-title">
      <h2 id="toc-title">Contents</h2>
      <ol>
        <xsl:for-each-group select="$headings" group-starting-with="h:h2">
          <li>
            <a href="#{@id}"><xsl:value-of select="."/></a>
            <xsl:if test="current-group()/self::h:h3">
              <ol>
                <xsl:for-each select="current-group()/self::h:h3">
                  <li><a href="#{@id}"><xsl:value-of select="."/></a></li>
                </xsl:for-each>
              </ol>
            </xsl:if>
          </li>
        </xsl:for-each-group>
      </ol>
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
        <nav class="element-index" aria-label="Elements">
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
        <thead><tr><th scope="col">Value</th><th scope="col">Definition</th></tr></thead>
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
            <pre tabindex="0"><code><xsl:value-of select="unparsed-text(base-uri(.))"/></code></pre>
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
        <div class="table-scroll" role="region" aria-label="Crosswalk table" tabindex="0">
          <table>
            <thead>
              <tr><xsl:for-each select="f:csv($rows[1])"><th scope="col"><xsl:value-of select="."/></th></xsl:for-each></tr>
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
