<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:include href="../shared/commonmark.xsl"/>
  <xsl:include href="../shared/partials.xsl"/>
  <xsl:output method="html"/>
  <xsl:param name="theme" select="'handbook'"/>
  <xsl:param name="slug" select="'index'"/>

  <xsl:template match="/xao-docs">
    <html lang="en" data-theme="handbook">
      <head>
        <xsl:apply-templates select="." mode="head-meta"/>
      </head>
      <body>
        <a class="skip-link" href="#content">Skip to specification</a>
        <header class="handbook-chrome">
          <a class="brand" href="/?theme=handbook">XAO SPECIFICATION HANDBOOK</a>
          <xsl:apply-templates select="." mode="theme-switcher"/>
        </header>

        <div class="handbook-page">
          <xsl:choose>
            <xsl:when test="error">
              <main id="content">
                <xsl:apply-templates select="." mode="error-content"/>
              </main>
            </xsl:when>
            <xsl:otherwise>
              <header class="spec-header">
                <p class="spec-eyebrow">Xao Framework Specification · Release {site/@version}</p>
                <h1 class="page-title">{page/@title}</h1>
                <xsl:if test="page/@description != ''">
                  <p class="spec-abstract">{page/@description}</p>
                </xsl:if>

                <dl class="spec-meta">
                  <div>
                    <dt>Document Slug</dt>
                    <dd><code>{page/@slug}</code></dd>
                  </div>
                  <div>
                    <dt>Section</dt>
                    <dd>{page/@section}</dd>
                  </div>
                  <div>
                    <dt>Audience</dt>
                    <dd>{page/@audience}</dd>
                  </div>
                  <div>
                    <dt>Status</dt>
                    <dd>{page/@status}</dd>
                  </div>
                  <div>
                    <dt>Source File</dt>
                    <dd><code>{page/@source-file}</code></dd>
                  </div>
                  <div>
                    <dt>XML Contract</dt>
                    <dd><a href="{request/@xml-url}">{request/@xml-url}</a></dd>
                  </div>
                </dl>
              </header>

              <xsl:if test="page/body/cm:document/cm:heading[@level='2']">
                <nav class="spec-index" aria-label="Specification sections">
                  <h2>Section Index</h2>
                  <ol>
                    <xsl:apply-templates select="page/body/cm:document/cm:heading[@level='2']" mode="toc"/>
                  </ol>
                </nav>
              </xsl:if>

              <main id="content" class="spec-body">
                <xsl:apply-templates select="page/body/cm:document"/>
              </main>

              <xsl:apply-templates select="." mode="prev-next"/>

              <section class="handbook-nav-appendix">
                <h2>Complete Handbook Index</h2>
                <xsl:apply-templates select="." mode="site-nav"/>
              </section>
            </xsl:otherwise>
          </xsl:choose>
        </div>

        <footer class="handbook-footer">
          <p>XaoDocs Print &amp; Specification Handbook · <a href="{site/@homepage}">xao.ndx.au</a></p>
        </footer>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
