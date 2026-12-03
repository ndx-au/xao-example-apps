<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:template match="xao-docs" mode="head-meta">
    <xsl:variable name="activeTheme" select="request/@theme"/>
    <xsl:variable name="cssHref" select="themes/theme[@id=$activeTheme]/@css"/>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title>
      <xsl:choose>
        <xsl:when test="error">Error {error/@status} — XaoDocs</xsl:when>
        <xsl:when test="page/@slug = 'index'">XaoDocs — Xao v1.0 Documentation</xsl:when>
        <xsl:otherwise>{page/@title} — XaoDocs</xsl:otherwise>
      </xsl:choose>
    </title>
    <xsl:if test="page and not(error)">
      <link rel="canonical" href="{if (page/@slug = 'index') then 'https://docs.xao.ndx.au/' else concat('https://docs.xao.ndx.au/doc/', page/@slug)}"/>
    </xsl:if>
    <link rel="stylesheet" href="{$cssHref}"/>
    <xsl:if test="$activeTheme != 'reader'">
      <script src="/assets/app.js" defer="defer"></script>
    </xsl:if>
  </xsl:template>

  <xsl:template match="xao-docs" mode="theme-switcher">
    <nav class="theme-switcher" aria-label="Switch XSLT 3.0 theme">
      <span class="theme-switcher-label">XSLT Theme:</span>
      <ul class="theme-list">
        <xsl:for-each select="themes/theme">
          <li>
            <a href="{if (../../request/@slug != '' and ../../request/@slug != 'index') then concat('/doc/', ../../request/@slug) else '/'}?theme={@id}" title="{@tagline} ({@audience})">
              <xsl:if test="@active='true'">
                <xsl:attribute name="aria-current">true</xsl:attribute>
                <xsl:attribute name="class">is-active</xsl:attribute>
              </xsl:if>
              <xsl:value-of select="@name"/>
            </a>
          </li>
        </xsl:for-each>
      </ul>
      <a class="xml-inspect-link" href="{request/@xml-url}" title="Inspect raw XML conglomeration document">Inspect XML</a>
    </nav>
  </xsl:template>

  <xsl:template match="xao-docs" mode="site-nav">
    <nav class="site-nav" aria-label="Documentation navigation">
      <xsl:for-each select="navigation/section">
        <div class="nav-section">
          <p class="nav-section-title">{@name}</p>
          <ul>
            <xsl:for-each select="item">
              <li>
                <a href="{if (@slug = 'index') then concat('/?theme=', ../../../request/@theme) else concat('/doc/', @slug, '?theme=', ../../../request/@theme)}">
                  <xsl:if test="@active='true'">
                    <xsl:attribute name="aria-current">page</xsl:attribute>
                    <xsl:attribute name="class">is-active</xsl:attribute>
                  </xsl:if>
                  <xsl:value-of select="@title"/>
                </a>
              </li>
            </xsl:for-each>
          </ul>
        </div>
      </xsl:for-each>
    </nav>
  </xsl:template>

  <xsl:template match="xao-docs" mode="prev-next">
    <xsl:if test="page/neighbors/prev or page/neighbors/next">
      <nav class="page-neighbors" aria-label="Adjacent documentation pages">
        <div class="neighbor-prev">
          <xsl:for-each select="page/neighbors/prev">
            <a href="{if (@slug = 'index') then concat('/?theme=', ../../../request/@theme) else concat('/doc/', @slug, '?theme=', ../../../request/@theme)}">
              <span class="neighbor-dir">Previous</span>
              <strong>{@title}</strong>
            </a>
          </xsl:for-each>
        </div>
        <div class="neighbor-next">
          <xsl:for-each select="page/neighbors/next">
            <a href="{if (@slug = 'index') then concat('/?theme=', ../../../request/@theme) else concat('/doc/', @slug, '?theme=', ../../../request/@theme)}">
              <span class="neighbor-dir">Next</span>
              <strong>{@title}</strong>
            </a>
          </xsl:for-each>
        </div>
      </nav>
    </xsl:if>
  </xsl:template>

  <xsl:template match="xao-docs" mode="error-content">
    <section class="error-panel" role="alert">
      <p class="eyebrow">HTTP {error/@status} · {error/@code}</p>
      <h1>Unable to display document</h1>
      <p>{error}</p>
      <p><a href="/?theme={request/@theme}">Return to XaoDocs home</a></p>
    </section>
  </xsl:template>

</xsl:stylesheet>
