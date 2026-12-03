<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:include href="../shared/commonmark.xsl"/>
  <xsl:include href="../shared/partials.xsl"/>
  <xsl:output method="html"/>
  <xsl:param name="theme" select="'atlas'"/>
  <xsl:param name="slug" select="'index'"/>

  <xsl:template match="/xao-docs">
    <html lang="en" data-theme="atlas">
      <head>
        <xsl:apply-templates select="." mode="head-meta"/>
      </head>
      <body>
        <a class="skip-link" href="#content">Skip to documentation content</a>
        <header class="atlas-header">
          <div class="atlas-header-inner">
            <a class="brand" href="/?theme=atlas">
              <span class="brand-mark">XAO</span>
              <span class="brand-sub">Docs · v{site/@version}</span>
            </a>
            <xsl:apply-templates select="." mode="theme-switcher"/>
          </div>
        </header>

        <div class="atlas-grid">
          <aside class="atlas-sidebar">
            <p class="panel-eyebrow">Reference Desk</p>
            <xsl:apply-templates select="." mode="site-nav"/>
          </aside>

          <main id="content" class="atlas-main">
            <xsl:choose>
              <xsl:when test="error">
                <xsl:apply-templates select="." mode="error-content"/>
              </xsl:when>
              <xsl:otherwise>
                <article class="doc-article">
                  <header class="doc-header">
                    <p class="doc-breadcrumb">{page/@section} · {page/@reading-minutes} min read</p>
                    <h1 class="page-title">{page/@title}</h1>
                    <xsl:if test="page/@description != ''">
                      <p class="doc-lead">{page/@description}</p>
                    </xsl:if>
                    <xsl:if test="page/tags/tag">
                      <ul class="tag-list" aria-label="Document tags">
                        <xsl:for-each select="page/tags/tag">
                          <li>{.}</li>
                        </xsl:for-each>
                      </ul>
                    </xsl:if>
                  </header>

                  <div class="doc-body">
                    <xsl:apply-templates select="page/body/cm:document"/>
                  </div>

                  <xsl:apply-templates select="." mode="prev-next"/>
                </article>
              </xsl:otherwise>
            </xsl:choose>
          </main>

          <aside class="atlas-outline">
            <xsl:if test="page/body/cm:document/cm:heading[@level='2']">
              <nav class="page-toc" aria-label="On this page">
                <p class="panel-eyebrow">On this page</p>
                <ul>
                  <xsl:apply-templates select="page/body/cm:document/cm:heading[@level='2']" mode="toc"/>
                </ul>
              </nav>
            </xsl:if>
          </aside>
        </div>

        <footer class="atlas-footer">
          <p>
            Built on <a href="{site/@repo}">Xao</a> ({site/@version}) + PHC ·
            <a href="{site/@homepage}">xao.ndx.au</a> ·
            Active XSLT theme: <strong>Atlas</strong>
          </p>
        </footer>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
