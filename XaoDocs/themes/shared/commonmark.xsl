<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:template match="cm:document">
    <xsl:apply-templates select="*[not(self::cm:heading[@level='1'] and not(preceding-sibling::*))]"/>
  </xsl:template>

  <xsl:template match="cm:heading">
    <xsl:variable name="hid" select="replace(replace(lower-case(normalize-space(.)), '[^a-z0-9]+', '-'), '^-|-$', '')"/>
    <xsl:element name="h{@level}">
      <xsl:attribute name="id" select="$hid"/>
      <xsl:apply-templates/>
    </xsl:element>
  </xsl:template>

  <xsl:template match="cm:heading[@level='2']" mode="toc">
    <xsl:variable name="hid" select="replace(replace(lower-case(normalize-space(.)), '[^a-z0-9]+', '-'), '^-|-$', '')"/>
    <li>
      <a href="#{$hid}"><xsl:value-of select="."/></a>
    </li>
  </xsl:template>

  <xsl:template match="cm:paragraph">
    <p><xsl:apply-templates/></p>
  </xsl:template>

  <xsl:template match="cm:text">
    <xsl:value-of select="."/>
  </xsl:template>

  <xsl:template match="cm:softbreak">
    <xsl:text> </xsl:text>
  </xsl:template>

  <xsl:template match="cm:linebreak">
    <br/>
  </xsl:template>

  <xsl:template match="cm:emph">
    <em><xsl:apply-templates/></em>
  </xsl:template>

  <xsl:template match="cm:strong">
    <strong><xsl:apply-templates/></strong>
  </xsl:template>

  <xsl:template match="cm:strikethrough">
    <del><xsl:apply-templates/></del>
  </xsl:template>

  <xsl:template match="cm:code">
    <code><xsl:value-of select="."/></code>
  </xsl:template>

  <xsl:template match="cm:code_block">
    <pre class="code-block">
      <xsl:if test="@info and @info != ''">
        <xsl:attribute name="data-lang" select="@info"/>
      </xsl:if>
      <code>
        <xsl:if test="@info and @info != ''">
          <xsl:attribute name="class" select="concat('language-', @info)"/>
        </xsl:if>
        <xsl:value-of select="."/>
      </code>
    </pre>
  </xsl:template>

  <xsl:template match="cm:link">
    <a href="{if ((starts-with(@destination, '/doc/') or @destination = '/') and /xao-docs/request/@theme != '' and not(contains(@destination, '?'))) then concat(@destination, '?theme=', /xao-docs/request/@theme) else @destination}">
      <xsl:if test="@title and @title != ''">
        <xsl:attribute name="title" select="@title"/>
      </xsl:if>
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <xsl:template match="cm:image">
    <img src="{@destination}" alt="{normalize-space(.)}" loading="lazy">
      <xsl:if test="@title and @title != ''">
        <xsl:attribute name="title" select="@title"/>
      </xsl:if>
    </img>
  </xsl:template>

  <xsl:template match="cm:list">
    <xsl:choose>
      <xsl:when test="@type='ordered'">
        <ol>
          <xsl:if test="@start and @start != '1'">
            <xsl:attribute name="start" select="@start"/>
          </xsl:if>
          <xsl:apply-templates/>
        </ol>
      </xsl:when>
      <xsl:otherwise>
        <ul>
          <xsl:if test="@tasklist='true'">
            <xsl:attribute name="class">task-list</xsl:attribute>
          </xsl:if>
          <xsl:apply-templates/>
        </ul>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="cm:item">
    <li><xsl:apply-templates/></li>
  </xsl:template>

  <xsl:template match="cm:taskitem">
    <li class="task-item">
      <input type="checkbox" disabled="disabled" aria-label="Task item">
        <xsl:if test="@completed='true'">
          <xsl:attribute name="checked">checked</xsl:attribute>
        </xsl:if>
      </input>
      <xsl:text> </xsl:text>
      <xsl:apply-templates/>
    </li>
  </xsl:template>

  <xsl:template match="cm:block_quote">
    <blockquote><xsl:apply-templates/></blockquote>
  </xsl:template>

  <xsl:template match="cm:thematic_break">
    <hr/>
  </xsl:template>

  <xsl:template match="cm:table">
    <div class="table-wrap" tabindex="0" role="region" aria-label="Table">
      <table>
        <xsl:if test="cm:table_header">
          <thead>
            <tr>
              <xsl:apply-templates select="cm:table_header/cm:table_cell" mode="th"/>
            </tr>
          </thead>
        </xsl:if>
        <xsl:if test="cm:table_row">
          <tbody>
            <xsl:apply-templates select="cm:table_row"/>
          </tbody>
        </xsl:if>
      </table>
    </div>
  </xsl:template>

  <xsl:template match="cm:table_cell" mode="th">
    <th scope="col"><xsl:apply-templates/></th>
  </xsl:template>

  <xsl:template match="cm:table_row">
    <tr><xsl:apply-templates select="cm:table_cell"/></tr>
  </xsl:template>

  <xsl:template match="cm:table_cell">
    <td><xsl:apply-templates/></td>
  </xsl:template>

</xsl:stylesheet>
