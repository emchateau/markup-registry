<?xml version="1.0" encoding="UTF-8"?>
<!-- CodeMeta 4.0 en XML — règles complémentaires à codemeta.rng -->
<schema xmlns="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2">
  <ns prefix="cm" uri="urn:markup-registry:codemeta:4.0"/>

  <pattern id="role">
    <rule context="cm:Role">
      <let name="property" value="local-name(..)"/>
      <let name="target" value="normalize-space(cm:author | cm:contributor | cm:maintainer)"/>
      <assert test="(cm:author | cm:contributor | cm:maintainer)/local-name() = $property">
        Un Role placé dans <value-of select="$property"/> doit désigner la personne ou
        l'organisation par un élément <value-of select="$property"/>.
      </assert>
      <assert role="warning" test="//*[@id = $target][not(self::cm:Role)]">
        Le Role désigne <value-of select="$target"/>, qui n'est décrit nulle part dans la notice.
      </assert>
      <report role="warning" test="cm:startDate and cm:endDate
                                   and string(cm:startDate) gt string(cm:endDate)">
        La date de début du rôle est postérieure à sa date de fin.
      </report>
    </rule>
  </pattern>

  <pattern id="types">
    <rule context="*[@type]">
      <let name="types" value="local-name(), tokenize(@type)"/>
      <report role="warning" test="count($types) ne count(distinct-values($types))">
        L'attribut type répète un type déjà déclaré (<value-of select="$types"/>).
      </report>
    </rule>
  </pattern>

  <pattern id="dates">
    <rule context="*[cm:dateCreated and cm:dateModified]">
      <report role="warning" test="string(cm:dateCreated) gt string(cm:dateModified)">
        dateCreated (<value-of select="cm:dateCreated"/>) est postérieure à
        dateModified (<value-of select="cm:dateModified"/>).
      </report>
    </rule>
  </pattern>

  <!-- CodeMeta recommande le vocabulaire de repostatus.org pour developmentStatus. -->
  <pattern id="development-status">
    <rule context="cm:developmentStatus[not(*)]">
      <assert role="warning" test="normalize-space() = ('abandoned', 'active', 'concept',
                                   'inactive', 'moved', 'suspended', 'unsupported', 'wip')">
        « <value-of select="normalize-space()"/> » n'est pas un statut de repostatus.org
        (abandoned, active, concept, inactive, moved, suspended, unsupported, wip).
      </assert>
    </rule>
  </pattern>
</schema>
