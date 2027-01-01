// ==UserScript==
// @name         Markdown preview: double-click to jump in Neovim
// @namespace    nvim-markdown-preview-jump
// @version      1.0.0
// @description  Double-click in a markdown-preview.nvim page to move the Neovim cursor there.
// @include      /^http:\/\/(localhost|127\.0\.0\.1):18[1-9]\d\d\/page\/\d+/
// @grant        none
// @run-at       document-idle
// ==/UserScript==

// Needs lua/custom/preview_jump.lua on the Neovim side.
(function () {
  'use strict'

  const PORT_OFFSET = 1000 // keep in sync with preview_jump.lua
  const TAGGED = '[data-source-line]'

  // The plugin's line numbers are 0-based
  const lineOf = (el) => Number(el.getAttribute('data-source-line')) + 1

  // How often needle occurs in the block before the given position. Equations
  // are left out, because Neovim leaves them out when it counts.
  function countBefore (block, node, offset, needle) {
    const range = document.createRange()
    range.setStart(block, 0)
    range.setEnd(node, offset)
    const part = range.cloneContents()
    part.querySelectorAll('.katex').forEach((el) => el.remove())
    return part.textContent.split(needle).length - 1
  }

  // The block that was clicked and the source lines it can come from
  function findBlock (target) {
    const tagged = [...document.querySelectorAll(TAGGED)]

    const row = target.closest('tr')
    const table = row && row.closest('table' + TAGGED)
    if (table) {
      // Row 0 is the header, and the line below it is the delimiter row
      const index = [...table.querySelectorAll('tr')].indexOf(row)
      const line = lineOf(table) + (index === 0 ? 0 : index + 1)
      return { block: row, line, last: line }
    }

    const own = target.closest(TAGGED)
    // Equations and code blocks have no line number: start from the one before
    const start = own || tagged.filter((el) =>
      el.compareDocumentPosition(target) & Node.DOCUMENT_POSITION_FOLLOWING).pop()
    const line = start ? lineOf(start) : 1
    const next = tagged.find((el) =>
      lineOf(el) > line && (target.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING))
    return {
      block: own || target.closest('pre'),
      since: own ? null : start,
      line,
      last: next ? Math.max(line, lineOf(next) - 1) : undefined
    }
  }

  const texOf = (katex) => {
    const el = katex.querySelector('annotation[encoding="application/x-tex"]')
    return el ? el.textContent.trim() : ''
  }

  // What to search for within those lines
  function findNeedle (target, { block, since }) {
    const katex = target.closest('.katex')
    if (katex) {
      const needle = texOf(katex)
      const same = [...document.querySelectorAll('.katex')].filter((el) =>
        texOf(el) === needle &&
        (block
          ? block.contains(el)
          : !since || (since.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING)))
      return { kind: 'tex', needle, nth: same.indexOf(katex) + 1 }
    }

    const selection = window.getSelection()
    const needle = selection.toString().trim()
    if (!block || !needle || !selection.rangeCount) return {}
    const { startContainer, startOffset } = selection.getRangeAt(0)
    if (!block.contains(startContainer)) return {}
    return {
      kind: block.matches('pre') ? 'code' : 'word',
      needle,
      nth: countBefore(block, startContainer, startOffset, needle) + 1
    }
  }

  document.addEventListener('dblclick', (event) => {
    const target = event.target
    // The page drops "/page" from its address once it has loaded
    const bufnr = Number((location.pathname.match(/(\d+)\/?$/) || [])[1])
    if (!bufnr || !(target instanceof Element) || !target.closest('.markdown-body')) return

    const found = findBlock(target)
    const { line, last } = found
    const message = { bufnr, line, last, ...findNeedle(target, found) }
    fetch(`http://127.0.0.1:${Number(location.port) + PORT_OFFSET}/jump`, {
      method: 'POST',
      body: JSON.stringify(message)
    }).then((response) => {
      if (!response.ok) console.warn('[preview jump] Neovim refused:', response.status)
    }).catch((error) => console.warn('[preview jump] cannot reach Neovim:', error))
  })
})()
