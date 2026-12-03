<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0"
    exclude-result-prefixes="cm"
    expand-text="yes">

  <xsl:include href="../shared/commonmark.xsl"/>
  <xsl:include href="../shared/partials.xsl"/>
  <xsl:output method="html"/>
  <xsl:param name="theme" select="'reader'"/>
  <xsl:param name="slug" select="'index'"/>

  <!-- Accessibility structural override: wrap every code block in a semantic figure with figcaption -->
  <xsl:template match="cm:code_block" priority="2">
    <figure class="code-figure">
      <figcaption>
        <xsl:choose>
          <xsl:when test="@info and @info != ''">Code example ({@info})</xsl:when>
          <xsl:otherwise>Code example</xsl:otherwise>
        </xsl:choose>
      </figcaption>
      <pre class="code-block">
        <code>
          <xsl:if test="@info and @info != ''">
            <xsl:attribute name="class" select="concat('language-', @info)"/>
          </xsl:if>
          <xsl:value-of select="."/>
        </code>
      </pre>
    </figure>
  </xsl:template>

  <xsl:template match="/xao-docs">
    <html lang="en" data-theme="reader">
      <head>
        <xsl:apply-templates select="." mode="head-meta"/>
      </head>
      <body>
        <nav class="skip-links" aria-label="Skip links">
          <a href="#doc-summary">Skip to document summary</a>
          <a href="#doc-toc">Skip to table of contents</a>
          <a href="#content">Skip to main article</a>
          <a href="#site-directory">Skip to all documentation pages</a>
        </nav>

        <header class="reader-banner">
          <p class="reader-brand">
            <a href="/?theme=reader">XaoDocs Accessible Linear Edition</a>
          </p>
          <xsl:apply-templates select="." mode="theme-switcher"/>
        </header>

        <xsl:choose>
          <xsl:when test="error">
            <main id="content" class="reader-main">
              <xsl:apply-templates select="." mode="error-content"/>
            </main>
          </xsl:when>
          <xsl:otherwise>
            <section id="doc-summary" class="reader-summary" aria-labelledby="doc-summary-title">
              <p id="doc-summary-title" class="summary-kicker">Document Summary</p>
              <h1 class="page-title">{page/@title}</h1>
              <xsl:if test="page/@description != ''">
                <p class="summary-description">{page/@description}</p>
              </xsl:if>
              <dl class="summary-facts">
                <div>
                  <dt>Section</dt>
                  <dd>{page/@section}</dd>
                </div>
                <div>
                  <dt>Target audience</dt>
                  <dd>{page/@audience}</dd>
                </div>
                <div>
                  <dt>Estimated reading time</dt>
                  <dd>{page/@reading-minutes} minute(s) ({page/@words} words)</dd>
                </div>
                <div>
                  <dt>Major sections</dt>
                  <dd>{count(page/body/cm:document/cm:heading[@level='2'])}</dd>
                </div>
              </dl>
            </section>

            <xsl:if test="page/body/cm:document/cm:heading[@level='2']">
              <nav id="doc-toc" class="reader-toc" aria-labelledby="doc-toc-title">
                <h2 id="doc-toc-title">Table of Contents</h2>
                <ol>
                  <xsl:apply-templates select="page/body/cm:document/cm:heading[@level='2']" mode="toc"/>
                </ol>
              </nav>
            </xsl:if>

            <main id="content" class="reader-main">
              <article aria-label="{page/@title}">
                <xsl:apply-templates select="page/body/cm:document"/>
              </article>
              <xsl:apply-templates select="." mode="prev-next"/>
            </main>
          </xsl:otherwise>
        </xsl:choose>

        <nav id="site-directory" class="reader-directory" aria-labelledby="site-directory-title">
          <h2 id="site-directory-title">All Documentation Pages</h2>
          <xsl:apply-templates select="." mode="site-nav"/>
        </nav>

        <footer class="reader-footer">
          <p>
            XaoDocs Accessible Linear Reader · Zero client-side JavaScript ·
            High-contrast WCAG AAA typography ·
            <a href="{request/@xml-url}">Inspect underlying XML document</a>
          </p>
          <a href="{site/@homepage}">Xao project home</a>
        </footer>
      </body>
    </html>
  </xsl:template>

</xsl:stylesheet>
