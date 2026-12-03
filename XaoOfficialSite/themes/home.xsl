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
        </main>
        <footer><div class="wrap">Xao · XML Application Objects</div></footer>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
