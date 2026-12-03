<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:include href="../shared/commonmark.xsl"/>
  <xsl:include href="../shared/partials.xsl"/>
  <xsl:output method="html"/>
  <xsl:param name="theme" select="'console'"/>
  <xsl:param name="slug" select="'index'"/>

  <xsl:template match="/xao-docs">
    <html lang="en" data-theme="console">
      <head>
        <xsl:apply-templates select="." mode="head-meta"/>
      </head>
      <body>
        <a class="skip-link" href="#content">Skip to operations modules</a>
        <header class="console-header">
          <a class="brand" href="/?theme=console">[ XAO ] OPS CONSOLE</a>
          <xsl:apply-templates select="." mode="theme-switcher"/>
        </header>

        <div class="console-grid">
          <aside class="console-rail">
            <p class="console-label">/var/xao/content</p>
            <xsl:apply-templates select="." mode="site-nav"/>
          </aside>

          <main id="content" class="console-main">
            <xsl:choose>
              <xsl:when test="error">
                <xsl:apply-templates select="." mode="error-content"/>
              </xsl:when>
              <xsl:otherwise>
                <div class="console-telemetry" aria-label="Document telemetry">
                  <span><strong>SLUG:</strong> {page/@slug}</span>
                  <span><strong>SECTION:</strong> {page/@section}</span>
                  <span><strong>STATUS:</strong> {page/@status}</span>
                  <span><strong>WORDS:</strong> {page/@words}</span>
                  <span><strong>READ:</strong> {page/@reading-minutes}m</span>
                  <span><strong>ENGINE:</strong> phc/xsl3</span>
                </div>

                <header class="console-doc-head">
                  <h1 class="page-title">{page/@title}</h1>
                  <xsl:if test="page/@description != ''">
                    <p class="console-desc">{page/@description}</p>
                  </xsl:if>
                  <div class="console-controls">
                    <button type="button" id="toggle-all-modules" data-expanded="true">Collapse all modules</button>
                    <a class="console-xml-btn" href="{request/@xml-url}">View source XML</a>
                  </div>
                </header>

                <xsl:if test="page/body/cm:document/*[not(self::cm:heading[@level='1'] and not(preceding-sibling::*))][not(self::cm:heading[@level='2']) and not(preceding-sibling::cm:heading[@level='2'])]">
                  <section class="console-lead-box">
                    <xsl:apply-templates select="page/body/cm:document/*[not(self::cm:heading[@level='1'] and not(preceding-sibling::*))][not(self::cm:heading[@level='2']) and not(preceding-sibling::cm:heading[@level='2'])]"/>
                  </section>
                </xsl:if>

                <div class="console-modules">
                  <xsl:for-each select="page/body/cm:document/cm:heading[@level='2']">
                    <xsl:variable name="h" select="."/>
                    <xsl:variable name="hid" select="replace(replace(lower-case(normalize-space(.)), '[^a-z0-9]+', '-'), '^-|-$', '')"/>
                    <details class="console-module" open="open" id="{$hid}">
                      <summary>
                        <span class="module-index">
                          <xsl:value-of select="if (position() lt 10) then concat('0', position()) else string(position())"/>
                        </span>
                        <span class="module-title"><xsl:value-of select="."/></span>
                      </summary>
                      <div class="module-body">
                        <xsl:apply-templates select="following-sibling::*[preceding-sibling::cm:heading[@level='2'][1] is $h][not(self::cm:heading[@level='2'])]"/>
                      </div>
                    </details>
                  </xsl:for-each>
                </div>

                <xsl:apply-templates select="." mode="prev-next"/>
              </xsl:otherwise>
            </xsl:choose>
          </main>
        </div>

        <footer class="console-footer">
          <span>Xao {site/@version} · Native XSLT 3.0 Operations View · Zero Sidecar · Zero Composer</span>
          <a href="{site/@homepage}">Xao project home</a>
        </footer>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
