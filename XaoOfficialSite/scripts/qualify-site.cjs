'use strict';

const assert = require('node:assert/strict');
const { chromium } = require('playwright');

const site = new URL(process.env.SITE_URL || 'http://127.0.0.1:8081').origin;
const docs = new URL(process.env.DOCS_URL || 'http://127.0.0.1:8080').origin;
const themes = ['atlas', 'folio', 'console', 'reader', 'handbook'];

async function inspectPage(page, canonical, title) {
    assert.equal(await page.locator('link[rel="canonical"]').count(), 1);
    assert.equal(await page.locator('link[rel="canonical"]').getAttribute('href'), canonical);
    assert.match(await page.title(), title);
    const [contentWidth, viewport] = await page.evaluate(() =>
        [document.documentElement.scrollWidth, document.documentElement.clientWidth]);
    assert.ok(contentWidth <= viewport, `Horizontal page overflow on ${page.url()}: ${contentWidth} at ${viewport}`);
}

async function tabToLink(page, destination) {
    const href = new URL(destination).href;
    const limit = await page.locator('a, button, summary, input, select, textarea, [tabindex]').count() + 2;
    for (let tab = 0; tab < limit; tab++) {
        await page.keyboard.press('Tab');
        const focused = await page.evaluate(() => {
            const element = document.activeElement;
            const rect = element.getBoundingClientRect();
            const style = getComputedStyle(element);
            return {
                href: element.href,
                visible: rect.width > 0 && rect.height > 0 && rect.top < innerHeight &&
                    rect.bottom > 0 && rect.left < innerWidth && rect.right > 0,
                indicator: style.outlineStyle !== 'none' && parseFloat(style.outlineWidth) > 0,
            };
        });
        if (focused.href === href) {
            assert.ok(focused.visible && focused.indicator, `Visible keyboard focus at ${href}`);
            await Promise.all([page.waitForURL(href), page.keyboard.press('Enter')]);
            return;
        }
    }
    throw new Error(`Keyboard could not reach ${href} on ${page.url()}`);
}

async function qualify(browser, width) {
    const page = await browser.newPage({ javaScriptEnabled: false, viewport: { width, height: 844 } });
    const siteCanonical = 'https://xao.ndx.au/';
    const docsCanonical = 'https://docs.xao.ndx.au/';
    await page.goto(site);
    await inspectPage(page, siteCanonical, /Xao.*XML Application Objects/);
    await tabToLink(page, docs + '/doc/getting-started');
    await inspectPage(page, docsCanonical + 'doc/getting-started', /Getting Started.*XaoDocs/);
    await tabToLink(page, site);
    await tabToLink(page, docs + '/doc/index');
    await inspectPage(page, docsCanonical, /XaoDocs.*Documentation/);

    for (const theme of themes) {
        await page.goto(site + '/?theme=' + theme);
        await inspectPage(page, siteCanonical, /Xao.*XML Application Objects/);
        assert.equal((await page.locator('.views [aria-current]').textContent()).trim().toLowerCase(), theme);
        await page.goto(docs + '/doc/index?theme=' + theme);
        await inspectPage(page, docsCanonical, /XaoDocs.*Documentation/);
        await page.goto(docs + '/doc/getting-started?theme=' + theme);
        await inspectPage(page, docsCanonical + 'doc/getting-started', /Getting Started.*XaoDocs/);
        assert.equal(await page.locator('html').getAttribute('data-theme'), theme);
    }
    await page.close();
    console.log(`Passed keyboard journey, titles, canonical URLs and five reading views at ${width}px`);
}

(async () => {
    const browser = await chromium.launch();
    try {
        for (const width of [375, 1440]) await qualify(browser, width);
    } finally {
        await browser.close();
    }
})().catch(error => { console.error(error); process.exitCode = 1; });
