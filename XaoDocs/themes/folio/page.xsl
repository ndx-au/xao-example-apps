<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:include href="../shared/commonmark.xsl"/>
  <xsl:include href="../shared/partials.xsl"/>
  <xsl:output method="html"/>
  <xsl:param name="theme" select="'folio'"/>
  <xsl:param name="slug" select="'index'"/>

  <xsl:template match="/xao-docs">
    <html lang="en" data-theme="folio">
      <head>
        <xsl:apply-templates select="." mode="head-meta"/>
      </head>
      <body>
        <a class="skip-link" href="#content">Skip to editorial spread</a>
        <header class="folio-topbar">
          <a class="brand" href="/?theme=folio">Xao / Technical Fieldnotes</a>
          <xsl:apply-templates select="." mode="theme-switcher"/>
        </header>

        <xsl:choose>
          <xsl:when test="error">
            <main id="content" class="folio-main">
              <xsl:apply-templates select="." mode="error-content"/>
            </main>
          </xsl:when>
          <xsl:otherwise>
            <section class="folio-spread">
              <div class="folio-spread-inner">
                <p class="folio-kicker">{page/@section} · Issue {site/@version} · {page/@reading-minutes} min read</p>
                <h1 class="page-title">{page/@title}</h1>
                <xsl:if test="page/@description != ''">
                  <p class="folio-deck">{page/@description}</p>
                </xsl:if>
                <div class="folio-meta-row">
                  <span>Audience: {page/@audience}</span>
                  <span>Words: {page/@words}</span>
                  <span>Source: <code>{page/@source-file}</code></span>
                </div>
                <details class="folio-library">
                  <summary>Open library index ({count(navigation/section/item)} documents)</summary>
                  <div class="folio-library-drawer">
                    <xsl:apply-templates select="." mode="site-nav"/>
                  </div>
                </details>
              </div>
            </section>

            <main id="content" class="folio-main">
              <xsl:if test="page/body/cm:document/*[not(self::cm:heading[@level='1'] and not(preceding-sibling::*))][not(self::cm:heading[@level='2']) and not(preceding-sibling::cm:heading[@level='2'])]">
                <section class="folio-prologue">
                  <xsl:apply-templates select="page/body/cm:document/*[not(self::cm:heading[@level='1'] and not(preceding-sibling::*))][not(self::cm:heading[@level='2']) and not(preceding-sibling::cm:heading[@level='2'])]"/>
                </section>
              </xsl:if>

              <xsl:for-each select="page/body/cm:document/cm:heading[@level='2']">
                <xsl:variable name="h" select="."/>
                <xsl:variable name="hid" select="replace(replace(lower-case(normalize-space(.)), '[^a-z0-9]+', '-'), '^-|-$', '')"/>
                <section class="folio-chapter" id="chapter-{position()}">
                  <div class="chapter-num" aria-hidden="true">
                    <xsl:value-of select="if (position() lt 10) then concat('0', position()) else string(position())"/>
                  </div>
                  <div class="chapter-content">
                    <h2 id="{$hid}"><xsl:apply-templates/></h2>
                    <xsl:apply-templates select="following-sibling::*[preceding-sibling::cm:heading[@level='2'][1] is $h][not(self::cm:heading[@level='2'])]"/>
                  </div>
                </section>
              </xsl:for-each>

              <xsl:apply-templates select="." mode="prev-next"/>
            </main>
          </xsl:otherwise>
        </xsl:choose>

        <footer class="folio-footer">
          <div class="folio-footer-inner">
            <xsl:if test="page/body/cm:document/cm:heading[@level='2']">
              <nav class="folio-chapter-index" aria-label="Chapter index">
                <p class="folio-kicker">Chapters in this issue</p>
                <ol>
                  <xsl:apply-templates select="page/body/cm:document/cm:heading[@level='2']" mode="toc"/>
                </ol>
              </nav>
            </xsl:if>
            <p class="folio-colophon">
              XaoDocs Editorial Folio · Transformed in-process by PHC <code>xee-xslt</code> ·
              <a href="{site/@homepage}">xao.ndx.au</a>
            </p>
          </div>
        </footer>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
