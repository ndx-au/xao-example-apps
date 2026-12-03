<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:cm="http://commonmark.org/xml/1.0" exclude-result-prefixes="cm" expand-text="yes">
  <xsl:output method="html" html-version="5"/>

  <xsl:template match="/official">
    <xsl:variable name="doc" select="page/cm:document"/>
    <xsl:variable name="topLinks" select="$doc/cm:list[1]/cm:item/cm:paragraph/cm:link"/>
    <xsl:variable name="startLink" select="$topLinks[@destination = '$start'][1]"/>
    <xsl:variable name="docsLink" select="$topLinks[@destination = '$docs'][1]"/>
    <xsl:variable name="sourceLink" select="$topLinks[starts-with(@destination, 'http')][1]"/>
    <xsl:variable name="revealLink" select="$topLinks[@destination = '/xml/example'][1]"/>

    <xsl:variable name="p200" select="$doc/cm:heading[@level='2'][1]"/>
    <xsl:variable name="p200Subs" select="$doc/cm:heading[@level='3'][count(preceding-sibling::cm:heading[@level='2']) = 1]"/>

    <xsl:variable name="p300" select="$doc/cm:heading[@level='2'][2]"/>
    <xsl:variable name="p300List" select="$doc/cm:list[count(preceding-sibling::cm:heading[@level='2']) = 2][1]"/>
    <xsl:variable name="readingViewLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Reading view')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:variable name="inspectLinkLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Inspect link')]]/cm:paragraph/cm:text, ''))"/>

    <xsl:variable name="p400" select="$doc/cm:heading[@level='2'][3]"/>
    <xsl:variable name="p400Subs" select="$doc/cm:heading[@level='3'][count(preceding-sibling::cm:heading[@level='2']) = 3]"/>
    <xsl:variable name="p400Lede" select="$p400Subs[1]"/>
    <xsl:variable name="p400Steps" select="$p400Subs[2]"/>
    <xsl:variable name="p400Extras" select="$p400Subs[position() &gt;= 3]"/>

    <xsl:variable name="footerHeading" select="$doc/cm:heading[@level='2'][4]"/>
    <xsl:variable name="footerPara" select="$doc/cm:paragraph[count(preceding-sibling::cm:heading[@level='2']) = 4][1]"/>

    <html lang="en" data-theme="{reading/@current}">
      <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width,initial-scale=1"/>
        <title>{page-meta/title}</title>
        <link rel="canonical" href="{page-meta/canonical}"/>
        <link rel="stylesheet" href="/assets/site.css"/>
      </head>
      <body>
        <a class="skip" href="#main">{page-meta/skip_label}</a>
        <div class="teletext-shell">
          <div class="teletext-first-screen">
            <header class="masthead">
              <a class="brand r-xao-logo" href="/" aria-label="{page-meta/brand}">
                <img src="/assets/plates/xao-logo.png" alt="{page-meta/brand}" width="616" height="236"/>
              </a>
              <div class="status-cell r-status-meta">
                <span class="page-code">{page-meta/page_code}</span>
                <span class="sep" aria-hidden="true"> · </span>
                <span class="runtime-badge">{page-meta/runtime_badge}</span>
              </div>
              <nav class="nav-bar r-nav-bar" aria-label="{page-meta/brand}">
                <div class="nav-links r-nav-links">
                  <a class="nav-primary" href="{links/@start}">{$startLink}</a>
                  <a class="nav-primary" href="{links/@docs}">{$docsLink}</a>
                  <a class="nav-secondary" href="{$sourceLink/@destination}">{$sourceLink}</a>
                </div>
                <span class="nav-engine r-nav-engine">{page-meta/engine_badge}</span>
              </nav>
            </header>

            <main id="main">
              <section class="hero-band" aria-labelledby="headline">
                <h1 id="headline" class="r-hero-headline">{$doc/cm:heading[@level='1'][1]}</h1>
                <a class="reveal-ticket r-reveal-ticket" href="{$revealLink/@destination}">
                  <span class="reveal-copy">
                    <span class="reveal-title">{$revealLink}</span>
                    <span class="reveal-path">{$revealLink/@destination}</span>
                  </span>
                  <svg class="reveal-icon" viewBox="0 0 32 38" width="32" height="38" aria-hidden="true">
                    <path d="M2 2h18l10 10v24H2z" fill="none" stroke="currentColor" stroke-width="2.5"/>
                    <path d="M20 2v10h10" fill="none" stroke="currentColor" stroke-width="2.5"/>
                    <path d="M11 21l-4 4 4 4M21 21l4 4-4 4M17 19l-2 12" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="square"/>
                  </svg>
                </a>
                <a class="primary-cta r-primary-cta" href="{links/@start}">
                  <span>{$startLink}</span>
                  <span aria-hidden="true">&gt;</span>
                </a>
              </section>

              <section aria-labelledby="pipeline" class="pipeline r-pipeline-section">
                <h2 id="pipeline" class="band-heading r-pipeline-heading">{$p200}</h2>
                <ol class="pipeline-steps">
                  <xsl:for-each select="$p200Subs">
                    <xsl:variable name="stepNum" select="if (position() &lt; 10) then concat('0', position()) else string(position())"/>
                    <xsl:variable name="stepTitle" select="normalize-space(replace(string-join(cm:text, ''), '·', ''))"/>
                    <li class="pipeline-step r-pipeline-step-{position()}">
                      <span class="step-main">
                        <span class="step-num">{$stepNum}</span>
                        <span class="step-body">
                          <span class="step-title">{$stepTitle}</span>
                          <code class="step-code">{cm:code[1]}</code>
                        </span>
                      </span>
                      <xsl:if test="position() &lt; last()">
                        <span class="pipeline-arrow r-pipeline-arrow-{position()}" aria-hidden="true">--&gt;&gt;</span>
                      </xsl:if>
                    </li>
                  </xsl:for-each>
                </ol>
              </section>

              <section class="example" id="example" aria-labelledby="example-title">
                <h2 id="example-title" class="band-heading r-example-heading">{$p300}</h2>
                <xsl:apply-templates select="example"/>
              </section>

              <nav aria-label="{$readingViewLabel}" class="views fastext-bar">
                <xsl:for-each select="reading/view">
                  <a href="/?theme={@id}#example" class="fastext-key fastext-{@id} r-fastext-{@id}">
                    <xsl:if test="@id = ../@current">
                      <xsl:attribute name="aria-current">true</xsl:attribute>
                    </xsl:if>
                    <xsl:value-of select="."/>
                  </a>
                </xsl:for-each>
              </nav>
            </main>
          </div>

          <section class="overview-band" aria-labelledby="overview-heading">
            <h2 id="overview-heading" class="band-heading overview-heading">{$p400}</h2>
            <div class="overview-grid">
              <div class="overview-lede">
                <xsl:apply-templates select="$p400Lede" mode="sub-heading"/>
                <div class="lede-copy">
                  <xsl:apply-templates select="$p400Lede" mode="sub-body"/>
                </div>
                <div class="overview-actions">
                  <a class="teletext-btn teletext-btn-primary" href="{links/@start}">{$startLink} &gt;</a>
                  <a class="teletext-btn" href="{links/@docs}">{$docsLink}</a>
                  <a class="teletext-btn teletext-btn-xml" href="{$revealLink/@destination}">{$inspectLinkLabel}</a>
                </div>
              </div>

              <div class="overview-steps">
                <h3>{$p400Steps}</h3>
                <ol class="overview-step-list">
                  <xsl:for-each select="$p200Subs">
                    <xsl:variable name="stepNum" select="if (position() &lt; 10) then concat('0', position()) else string(position())"/>
                    <xsl:variable name="stepTitle" select="normalize-space(replace(string-join(cm:text, ''), '·', ''))"/>
                    <li>
                      <div class="ov-step-head">
                        <span class="ov-num">{$stepNum}</span>
                        <strong>{$stepTitle}</strong>
                        <code>{cm:code[1]}</code>
                      </div>
                      <xsl:apply-templates select="." mode="sub-body"/>
                    </li>
                  </xsl:for-each>
                </ol>
              </div>
            </div>

            <xsl:if test="$p400Extras">
              <div class="extra-sections">
                <xsl:for-each select="$p400Extras">
                  <article class="extra-section">
                    <h3>{.}</h3>
                    <xsl:apply-templates select="." mode="sub-body"/>
                  </article>
                </xsl:for-each>
              </div>
            </xsl:if>
          </section>

          <footer class="teletext-footer">
            <span class="footer-brand"><xsl:apply-templates select="$footerPara/node()"/></span>
            <nav class="footer-nav" aria-label="{$footerHeading}">
              <a href="/">{page-meta/brand}</a>
              <a href="{links/@start}">{$startLink}</a>
              <a href="{links/@docs}">{$docsLink}</a>
              <a href="{$sourceLink/@destination}">{$sourceLink}</a>
              <a href="{$revealLink/@destination}">{$revealLink/@destination}</a>
            </nav>
          </footer>
        </div>
      </body>
    </html>
  </xsl:template>

  <xsl:template match="cm:heading" mode="sub-heading">
    <h3>{.}</h3>
  </xsl:template>

  <xsl:template match="cm:heading" mode="sub-body">
    <xsl:variable name="h" select="."/>
    <xsl:variable name="h2" select="preceding-sibling::cm:heading[@level='2'][1]"/>
    <xsl:apply-templates select="following-sibling::*[not(self::cm:heading)][preceding-sibling::cm:heading[@level='3'][1] is $h][preceding-sibling::cm:heading[@level='2'][1] is $h2]"/>
  </xsl:template>

  <xsl:template match="example">
    <xsl:variable name="doc" select="../page/cm:document"/>
    <xsl:variable name="p300List" select="$doc/cm:list[count(preceding-sibling::cm:heading[@level='2']) = 2][1]"/>
    <xsl:variable name="mdLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Markdown source')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:variable name="xmlLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Imported XML')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:variable name="resLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Published result')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:variable name="statusLabel" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Status')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:variable name="specimenTag" select="string($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Specimen tag')]]/cm:paragraph/cm:code[1])"/>
    <xsl:variable name="tableCaption" select="normalize-space(string-join($p300List/cm:item[cm:paragraph/cm:strong[starts-with(normalize-space(.), 'Table caption')]]/cm:paragraph/cm:text, ''))"/>
    <xsl:choose>
      <xsl:when test="../reading/@current = 'folio'">
        <article class="folio-example">
          <div class="folio-lead">
            <h3>{$resLabel}</h3>
            <div class="result-frame">
              <div class="result-bar">
                <svg class="doc-icon" viewBox="0 0 18 22" width="16" height="20" aria-hidden="true">
                  <path d="M2 2h9l5 5v13H2z" fill="none" stroke="currentColor" stroke-width="2"/>
                  <path d="M11 2v5h5" fill="none" stroke="currentColor" stroke-width="2"/>
                </svg>
                <span class="status-pill">{$statusLabel}</span>
              </div>
              <xsl:apply-templates select="cm:document"/>
            </div>
          </div>
          <aside class="folio-aside">
            <h3>{$mdLabel}</h3>
            <xsl:apply-templates select="markdown" mode="code-block"/>
            <h3>{$xmlLabel}</h3>
            <xsl:apply-templates select="." mode="xml-display"/>
          </aside>
        </article>
      </xsl:when>
      <xsl:when test="../reading/@current = 'console'">
        <div class="console-example">
          <details open="open">
            <summary>{$mdLabel}</summary>
            <xsl:apply-templates select="markdown" mode="code-block"/>
          </details>
          <details open="open">
            <summary>{$xmlLabel}</summary>
            <xsl:apply-templates select="." mode="xml-display"/>
          </details>
          <details open="open">
            <summary>{$resLabel}</summary>
            <div class="result-frame">
              <div class="result-bar">
                <span class="status-pill">{$statusLabel}</span>
              </div>
              <xsl:apply-templates select="cm:document"/>
            </div>
          </details>
        </div>
      </xsl:when>
      <xsl:when test="../reading/@current = 'reader'">
        <div class="reader-example">
          <div class="reader-lead">
            <h3>{$resLabel}</h3>
            <div class="result-frame">
              <div class="result-bar">
                <span class="status-pill">{$statusLabel}</span>
              </div>
              <xsl:apply-templates select="cm:document"/>
            </div>
          </div>
          <figure>
            <figcaption>{$mdLabel}</figcaption>
            <xsl:apply-templates select="markdown" mode="code-block"/>
          </figure>
          <figure>
            <figcaption>{$xmlLabel}</figcaption>
            <xsl:apply-templates select="." mode="xml-display"/>
          </figure>
        </div>
      </xsl:when>
      <xsl:when test="../reading/@current = 'handbook'">
        <table class="handbook-example">
          <caption>{$tableCaption}</caption>
          <tbody>
            <tr>
              <th scope="row">{$mdLabel}</th>
              <td><xsl:apply-templates select="markdown" mode="code-block"/></td>
            </tr>
            <tr>
              <th scope="row">{$xmlLabel}</th>
              <td><xsl:apply-templates select="." mode="xml-display"/></td>
            </tr>
            <tr>
              <th scope="row">{$resLabel}</th>
              <td>
                <div class="result-frame">
                  <div class="result-bar">
                    <span class="status-pill">{$statusLabel}</span>
                  </div>
                  <xsl:apply-templates select="cm:document"/>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </xsl:when>
      <xsl:otherwise>
        <dl class="atlas-example">
          <div class="atlas-col r-example-markdown">
            <dt>{$mdLabel}</dt>
            <dd>
              <xsl:if test="string-length($specimenTag) &gt; 0">
                <p class="specimen-tag" aria-hidden="true">{$specimenTag}</p>
              </xsl:if>
              <xsl:apply-templates select="markdown" mode="code-block"/>
            </dd>
          </div>
          <div class="atlas-col r-example-xml">
            <dt>{$xmlLabel}</dt>
            <dd><xsl:apply-templates select="." mode="xml-display"/></dd>
          </div>
          <div class="atlas-col r-example-result">
            <dt>{$resLabel}</dt>
            <dd>
              <div class="result-frame">
                <div class="result-bar">
                  <svg class="doc-icon" viewBox="0 0 18 22" width="16" height="20" aria-hidden="true">
                    <path d="M2 2h9l5 5v13H2z" fill="none" stroke="currentColor" stroke-width="2"/>
                    <path d="M11 2v5h5" fill="none" stroke="currentColor" stroke-width="2"/>
                  </svg>
                  <span class="status-pill">{$statusLabel}</span>
                </div>
                <xsl:apply-templates select="cm:document"/>
              </div>
            </dd>
          </div>
        </dl>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="example" mode="xml-display">
    <xsl:choose>
      <xsl:when test="../example-xml-tokens/token">
        <pre class="xml-tokens"><code><xsl:for-each select="../example-xml-tokens/token"><span class="xml-{@kind} xml-lvl-{@level}" data-break="{@break}"><xsl:value-of select="."/></span></xsl:for-each></code></pre>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="../example-xml" mode="code-block"/>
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
  <xsl:template match="cm:link">
    <xsl:variable name="dest" select="if (@destination = '$start') then /official/links/@start else if (@destination = '$docs') then /official/links/@docs else string(@destination)"/>
    <a href="{$dest}"><xsl:apply-templates/></a>
  </xsl:template>
  <xsl:template match="cm:list">
    <xsl:choose>
      <xsl:when test="@type = 'ordered'"><ol><xsl:apply-templates/></ol></xsl:when>
      <xsl:otherwise><ul><xsl:apply-templates/></ul></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="cm:item"><li><xsl:apply-templates/></li></xsl:template>
  <xsl:template match="cm:block_quote"><blockquote><xsl:apply-templates/></blockquote></xsl:template>
</xsl:stylesheet>
