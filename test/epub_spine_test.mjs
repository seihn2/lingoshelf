// Run with node --test test/epub_spine_test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'

test('EPUB package spine builds section CFIs without a reading filter', async () => {
    const source = await readFile(new URL('../assets/foliate-js/src/epubcfi.js', import.meta.url))
    const { fromElements } = await import('data:text/javascript;base64,' + source.toString('base64'))
    globalThis.NodeFilter = { FILTER_SKIP: 3 }
    const doc = {}
    const element = parentNode => {
        const node = { nodeType: 1, childNodes: [], ownerDocument: doc, parentNode }
        parentNode?.childNodes.push(node)
        return node
    }
    const root = doc.documentElement = element()
    element(root) // metadata
    element(root) // manifest
    const spine = element(root)
    const items = [element(spine), element(spine)]
    assert.deepEqual(fromElements(items), ['epubcfi(/6/2)', 'epubcfi(/6/4)'])
})

const js = await readFile(new URL('../assets/foliate-js/src/progress.js', import.meta.url))
const { viewportProgress, positionChanged, SectionProgress, readingCfi } =
    await import('data:text/javascript;base64,' + js.toString('base64'))

test('ignore transient empty page slots and clamp boundary spacers', () => {
    const base = { size: 800, start: 800, viewSize: 1600, page: 1, pages: 2 }
    assert.equal(viewportProgress(base), null)
    assert.equal(viewportProgress({ ...base, size: 0, pages: Infinity }), null)
    const one = viewportProgress({ ...base, viewSize: 2400, pages: 3 })
    assert.deepEqual(one, { chapterLocation: { current: 1, total: 1 }, fraction: 0, size: 1 })
    for (const page of [0, 1, 2, 3]) {
        const result = viewportProgress({ ...base, viewSize: 3200, pages: 4, page })
        assert.equal(result.chapterLocation.current, page < 2 ? 1 : 2)
        assert.equal(result.chapterLocation.total, 2)
        const progress = new SectionProgress([{ size: 400 }, { size: 400 }], 60, 80)
        assert.equal(progress.getProgress(0, result.fraction, result.size).fraction, page < 2 ? 0.25 : 0.5)
    }
})

test('resizing updates page counts even when CFI is unchanged', () => {
    const position = { cfi: 'epubcfi(sample)', fraction: .5, chapterLocation: { current: 1, total: 2 } }
    assert.equal(positionChanged(position, { ...position }), false)
    assert.equal(positionChanged(position, { ...position, chapterLocation: { current: 1, total: 3 } }), true)
    assert.equal(positionChanged(position, { ...position, fraction: .25 }), true)
    assert.equal(positionChanged(null, position), true)
    assert.equal(positionChanged(null, { ...position, cfi: '' }), false)
})

test('a scrolled book has no horizontal spacer pages', () => {
    const screen = { scrolled: true, size: 600, viewSize: 300, start: 0 }
    assert.deepEqual(viewportProgress(screen).chapterLocation, { current: 1, total: 1 })
    assert.deepEqual(viewportProgress({ ...screen, viewSize: 1200, start: 600 }).chapterLocation,
        { current: 2, total: 2 })
})

test('reflow keeps the navigated text for reopening without changing the visible range', () => {
    const doc = {}
    const range = cfi => ({ cfi, startContainer: { ownerDocument: doc, isConnected: true } })
    const selected = range('original')
    const encode = r => r.cfi
    const visible = range('earlier text')
    const resume = readingCfi(visible, selected, encode, visible.cfi)
    assert.equal(resume, selected.cfi)
    assert.equal(visible.cfi, 'earlier text')
    assert.equal(readingCfi(visible, visible, encode, visible.cfi), visible.cfi)
    for (const unrelated of [0, 0.5, null, {}, { startContainer: { ownerDocument: {} } },
        { startContainer: { ownerDocument: doc, isConnected: false } }]) {
        assert.equal(readingCfi(visible, unrelated, encode, visible.cfi), visible.cfi)
    }
    const last = { cfi: visible.cfi, resumeCfi: resume, fraction: .2 }
    assert.equal(positionChanged(last, { ...last }), false)
    assert.equal(positionChanged(last, { ...last, resumeCfi: visible.cfi }), true)
})
