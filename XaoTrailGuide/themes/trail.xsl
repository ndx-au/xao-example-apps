<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:t="urn:xao:trail" exclude-result-prefixes="t">
  <xsl:output method="html" html-version="5" encoding="UTF-8"/>
  <xsl:template match="/guide">
    <html lang="en">
      <head>
        <meta name="viewport" content="width=device-width,initial-scale=1"/>
        <title><xsl:value-of select="route/@title"/> — Xao Trail Guide</title>
        <link rel="stylesheet" href="/assets/trail.css"/>
      </head>
      <body>
        <a class="skip" href="#guide">Skip to trail guide</a>
        <header><div class="masthead"><a class="brand" href="/">Xao Trail Guide</a>
          <nav aria-label="Trails"><a href="/trail/tunnel-loop"><xsl:if test="route/@id='tunnel-loop'"><xsl:attribute name="aria-current">page</xsl:attribute></xsl:if>Tunnel Loop</a><a href="/trail/meadow-walk"><xsl:if test="route/@id='meadow-walk'"><xsl:attribute name="aria-current">page</xsl:attribute></xsl:if>Meadow Walk</a></nav>
        </div></header>
        <main id="guide">
          <section class="intro"><h1><xsl:value-of select="route/@title"/></h1>
            <p><xsl:value-of select="route"/></p>
            <a class="inspect" href="/xml/{route/@id}">Inspect XML</a>
          </section>
          <div class="layout"><div class="route">
            <nav class="overview" aria-labelledby="overview-title"><h2 id="overview-title">Route overview</h2>
              <ol><xsl:for-each select="stops/fragment/t:stop"><li><a href="#{@id}"><xsl:value-of select="@title"/></a>
                <xsl:if test="@light-required='yes'"><span class="light">Light required</span></xsl:if>
              </li></xsl:for-each></ol>
            </nav>
            <section class="notes" aria-labelledby="notes-title"><h2 id="notes-title">Stop notes</h2>
              <xsl:for-each select="stops/fragment/t:stop"><article id="{@id}">
                <xsl:if test="/guide/route/@id='tunnel-loop'"><img src="/assets/{@id}.webp" alt="" loading="lazy"/></xsl:if>
                <div><h3><xsl:value-of select="@title"/></h3>
                <p><xsl:value-of select="t:note"/></p>
                <xsl:for-each select="t:gear"><a class="gear" href="#{@checklist-ref}"><xsl:value-of select="@label"/></a></xsl:for-each>
              </div></article></xsl:for-each>
            </section>
          </div><aside aria-labelledby="packing-title"><h2 id="packing-title">Packing list</h2>
            <xsl:choose><xsl:when test="packing-list/item"><ul class="packing">
              <xsl:for-each select="packing-list/item"><li id="{@id}"><h3><xsl:value-of select="@label"/></h3>
                <ul><xsl:for-each select="use"><xsl:variable name="stop-id" select="@stop"/>
                  <li><a href="#{@stop}"><xsl:value-of select="/guide/stops/fragment/t:stop[@id=$stop-id]/@title"/></a></li>
                </xsl:for-each></ul>
              </li></xsl:for-each>
            </ul></xsl:when><xsl:otherwise><p>No equipment listed for this trail.</p></xsl:otherwise></xsl:choose>
          </aside></div>
        </main>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
