-- mdformat with plugins for tables and for $...$ / $$...$$ math.
-- Without mdformat-dollarmath, mdformat escapes the LaTeX inside equations.
-- mdformat stays at 0.7.x because mdformat-dollarmath 0.0.5 requires mdformat<0.8.0.
-- Keep the version in sync with ensure_installed in lua/custom/plugins/lsp.lua.
return {
  name = 'mdformat',
  description = 'CommonMark compliant Markdown formatter, with table and math plugins.',
  homepage = 'https://github.com/executablebooks/mdformat',
  licenses = { 'MIT' },
  languages = { 'Markdown' },
  categories = { 'Formatter' },
  source = {
    id = 'pkg:pypi/mdformat@0.7.22',
    extra_packages = { 'mdformat-gfm==1.0.0', 'mdformat-dollarmath==0.0.5' },
  },
  bin = { mdformat = 'pypi:mdformat' },
}
