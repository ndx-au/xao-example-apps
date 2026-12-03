<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0" exclude-result-prefixes="cm" expand-text="yes">
  <xsl:output method="html" html-version="5"/>
  <xsl:template match="/official">
    <html lang="en">
      <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width,initial-scale=1"/>
        <title>Xao — XML Application Objects for PHP</title>
        <link rel="canonical" href="https://xao.ndx.au/"/>
        <link rel="stylesheet" href="/assets/site.css"/>
      </head>
      <body>
        <a class="skip" href="#main">Skip to content</a>
        <header><div class="wrap mast">
          <a class="brand" href="/" aria-label="Xao home">Xao</a>
          <nav aria-label="Project"><a href="{links/@start}">Get started</a><a href="{links/@docs}">Read the docs</a><a href="{links/@source}">Source</a></nav>
        </div></header>
        <main id="main" class="wrap">
          <section class="intro" aria-labelledby="headline">
            <p class="meta"><b>XML Application Objects</b> PHP / PHC + XSLT 3.0</p>
            <h1 id="headline">From Markdown to a page you can inspect.</h1>
            <p class="lede"><xsl:value-of select="cm:document/cm:paragraph"/></p>
            <div class="actions"><a class="primary" href="{links/@start}">Get started <span aria-hidden="true">→</span></a><a href="{links/@docs}">Read the docs</a></div>
          </section>
          <section aria-labelledby="pipeline" class="pipeline">
            <h2 id="pipeline">How Xao builds a page</h2>
            <ol>
              <li><h3>Aggregate</h3><p>Read Markdown and bring structured sources into PHP on PHC.</p><code>content.md</code></li>
              <li><h3>Assemble</h3><p>Import the source nodes into one inspectable XML document.</p><code>Xao\DomDoc</code></li>
              <li><h3>Transform</h3><p>Apply an XSLT stylesheet to turn that tree into accessible HTML.</p><code>page.xsl → HTML</code></li>
            </ol>
          </section>
          <section class="example" id="example" aria-labelledby="example-title">
            <h2 id="example-title">Inside a working page</h2>
            <nav aria-label="Reading view" class="views">
              <span>Reading view</span>
              <xsl:for-each select="reading/view">
                <a href="/?theme={@id}#example">
                  <xsl:if test="@id = ../@current"><xsl:attribute name="aria-current">true</xsl:attribute></xsl:if>
                  <xsl:value-of select="."/>
                </a>
              </xsl:for-each>
            </nav>
            <xsl:apply-templates select="example"/>
            <a href="/xml/example">Inspect the example XML</a>
          </section>
        </main>
        <footer><div class="wrap">Xao · XML Application Objects</div></footer>
      </body>
    </html>
  </xsl:template>
  <xsl:template match="example">
    <xsl:choose>
      <xsl:when test="../reading/@current = 'folio'">
        <article class="folio-example">
          <h3>Published result</h3><xsl:apply-templates select="cm:document"/>
          <aside><h3>Manuscript</h3><xsl:apply-templates select="markdown" mode="code-block"/>
            <h3>Imported XML</h3><xsl:apply-templates select="../example-xml" mode="code-block"/></aside>
        </article>
      </xsl:when>
      <xsl:when test="../reading/@current = 'console'">
        <div class="console-example">
          <details open="open"><summary>Markdown input</summary><xsl:apply-templates select="markdown" mode="code-block"/></details>
          <details open="open"><summary>Imported XML</summary><xsl:apply-templates select="../example-xml" mode="code-block"/></details>
          <details open="open"><summary>Published result</summary><xsl:apply-templates select="cm:document"/></details>
        </div>
      </xsl:when>
      <xsl:when test="../reading/@current = 'reader'">
        <div class="reader-example">
          <h3>Published result</h3><xsl:apply-templates select="cm:document"/>
          <figure><figcaption>Markdown source</figcaption><xsl:apply-templates select="markdown" mode="code-block"/></figure>
          <figure><figcaption>Imported XML</figcaption><xsl:apply-templates select="../example-xml" mode="code-block"/></figure>
        </div>
      </xsl:when>
      <xsl:when test="../reading/@current = 'handbook'">
        <table class="handbook-example">
          <caption>Page transformation</caption>
          <tbody>
            <tr><th scope="row">Markdown</th><td><xsl:apply-templates select="markdown" mode="code-block"/></td></tr>
            <tr><th scope="row">Imported XML</th><td><xsl:apply-templates select="../example-xml" mode="code-block"/></td></tr>
            <tr><th scope="row">Published result</th><td><xsl:apply-templates select="cm:document"/></td></tr>
          </tbody>
        </table>
      </xsl:when>
      <xsl:otherwise>
        <dl class="atlas-example">
          <dt>Markdown source</dt><dd><xsl:apply-templates select="markdown" mode="code-block"/></dd>
          <dt>Imported XML</dt><dd><xsl:apply-templates select="../example-xml" mode="code-block"/></dd>
          <dt>Published result</dt><dd><xsl:apply-templates select="cm:document"/></dd>
        </dl>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="*" mode="code-block"><pre><code><xsl:value-of select="."/></code></pre></xsl:template>
  <xsl:template match="cm:document"><div class="published"><xsl:apply-templates/></div></xsl:template>
  <xsl:template match="cm:paragraph"><p><xsl:apply-templates/></p></xsl:template>
  <xsl:template match="cm:strong"><strong><xsl:apply-templates/></strong></xsl:template>
  <xsl:template match="cm:emph"><em><xsl:apply-templates/></em></xsl:template>
  <xsl:template match="cm:code"><code><xsl:value-of select="."/></code></xsl:template>
  <xsl:template match="cm:text"><xsl:value-of select="."/></xsl:template>
  <xsl:template match="cm:html_block"/>
  <xsl:template match="cm:html_inline"/>
</xsl:stylesheet>
