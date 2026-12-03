<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="3.0">
  <xsl:output method="html" html-version="5"/>
  <xsl:template match="/enquiry">
    <html lang="en"><head>
      <meta charset="utf-8"/><meta name="viewport" content="width=device-width, initial-scale=1"/>
      <title>Project correspondence · Xao Mail Forms</title>
      <link rel="stylesheet" href="/assets/contact.css"/>
    </head><body>
      <header><a href="/">Xao Mail Forms</a></header>
      <main><article>
        <xsl:choose><xsl:when test="draft">
          <h1>Your draft is ready.</h1>
          <p>Open your email app to review and send your enquiry.</p>
          <dl><dt>Topic</dt><dd><xsl:value-of select="draft"/></dd>
              <dt>Recipient</dt><dd><xsl:value-of select="draft/@mailbox"/></dd></dl>
          <a class="primary" href="{draft/@href}">Open email draft</a>
          <p><a href="/">Write another enquiry</a></p>
        </xsl:when><xsl:otherwise>
          <h1>Contact enquiry</h1>
          <p>Choose a topic and compose your message. You’ll review and send the draft in your email app.</p>
          <xsl:if test="error"><p class="error" role="alert"><xsl:value-of select="error"/></p></xsl:if>
          <form method="post" action="/">
            <fieldset><legend>Choose a topic</legend><div class="choices">
              <xsl:for-each select="topics/topic"><label class="choice">
                <input type="radio" name="topic" required="required" value="{@slug}">
                  <xsl:if test="@selected='true'"><xsl:attribute name="checked">checked</xsl:attribute></xsl:if>
                </input><span><xsl:value-of select="."/></span>
              </label></xsl:for-each>
            </div></fieldset>
            <label for="message">Message</label>
            <textarea name="message" id="message" rows="6" aria-describedby="limit" required="required"><xsl:value-of select="message"/></textarea>
            <div class="actions"><small id="limit">Up to 8,000 UTF-8 bytes.</small><button class="primary" type="submit">Prepare draft</button></div>
          </form>
        </xsl:otherwise></xsl:choose>
      </article></main>
    </body></html>
  </xsl:template>
</xsl:stylesheet>
