-- Math snippets that expand as you type, inside math only ($…$, $$…$$,
-- \[…\], equation, align, DispWithArrows…; not in \text{} or \Arrow{}), in
-- .tex, .qmd and .md. Loaded by LuaSnip as the "math" filetype, which tex,
-- quarto and markdown extend (~/.config/nvim/lua/plugins/snippets.lua);
-- the math zones come from ~/.config/nvim/lua/mathzone.lua.
--
-- Symbols win over names: <= is \leq, // is \frac{}{}, _ is _{}, ^ is ^{}.
-- Word triggers (sum, dv, ket...) need a non-letter before them and never
-- fire after a backslash, so \sum typed by hand stays \sum.
-- The physics commands render everywhere: the PDF loads physics, HTML and
-- EPUB get the plain forms from extensions/phu/phu-macros.tex. \bra, \ket
-- and \braket use the braket syntax: \braket{a|b}, \braket{a|A|b}.

local function math_cond(line_to_cursor, trigger)
  local before = line_to_cursor:sub(1, #line_to_cursor - #trigger)
  if before:sub(-1) == "\\" then return false end
  return require("mathzone").in_math()
end

-- prose in .tex and .qmd only: in plain markdown (READMEs, guides) mk is mkdir
local function text_cond(line_to_cursor, trigger)
  local before = line_to_cursor:sub(1, #line_to_cursor - #trigger)
  if before:sub(-1) == "\\" or vim.bo.filetype == "markdown" then return false end
  return require("mathzone").in_text()
end

local auto = {}

-- trigger -> plain text (priority: for two triggers that end the same text)
local function sym(trig, out, word, priority)
  table.insert(auto, s({ trig = trig, wordTrig = word or false, snippetType = "autosnippet", desc = out,
    priority = priority }, { t(out) }, { condition = math_cond }))
end

-- trigger -> snippet body in LSP syntax ($1, ${1:x}, $0)
local function body(trig, lsp, word, desc)
  table.insert(auto, s({ trig = trig, wordTrig = word or false, snippetType = "autosnippet", desc = desc or lsp },
    parse(nil, lsp), { condition = math_cond }))
end

-- relations and arrows
sym("<=", "\\leq ")
sym(">=", "\\geq ")
sym("!=", "\\neq ")
sym("==", "\\equiv ")
sym("~~", "\\approx ")
sym("~=", "\\simeq ")
sym(":=", "\\coloneqq ")
sym("<<", "\\ll ")
sym(">>", "\\gg ")
sym("->", "\\to ")
sym("<-", "\\gets ")
sym("=>", "\\implies ")
sym("\\leq >", "\\iff ") -- <=> (the <= has already become \leq)
sym("\\gets >", "\\leftrightarrow ") -- <->
sym("|->", "\\mapsto ", false, 2000) -- before -> takes it
sym("prop", "\\propto ", true)

-- operators
sym("+-", "\\pm ")
sym("-+", "\\mp ")
sym("**", "\\cdot ")
sym("xx", "\\times ", true)
sym("...", "\\dots ")
sym("oo", "\\infty", true)
sym("part", "\\partial ", true)
sym("nab", "\\nabla ", true)
sym("ell", "\\ell", true)
sym("hb", "\\hbar", true)

-- sets and logic
sym("inn", "\\in ", true)
sym("notin", "\\notin ", true)
sym("cc", "\\subset ", true)
sym("c=", "\\subseteq ")
sym("cup", "\\cup ", true)
sym("cap", "\\cap ", true)
sym("AA", "\\forall ", true)
sym("EE", "\\exists ", true)
sym("0/", "\\emptyset ", true)
sym("RR", "\\R", true)
sym("CC", "\\C", true)
sym("NN", "\\N", true)
sym("ZZ", "\\Z", true)
sym("QQ", "\\Q", true)

-- structure: _ and ^ always take braces; Tab leaves them
body("_", "_{$1}$0", false, "_{}")
body("^", "^{$1}$0", false, "^{}")
body("//", "\\frac{$1}{$2}$0", false, "\\frac{}{}")
body("sr", "^{2}")
body("cb", "^{3}")
body("inv", "^{-1}")
body("TT", "^{\\top}")
body("dag", "^{\\dagger}")
body("sq", "\\sqrt{$1}$0", true)
body("sum", "\\sum_{${1:i=1}}^{${2:n}} $0", true)
body("prod", "\\prod_{${1:i=1}}^{${2:n}} $0", true)
body("int", "\\int_{$1}^{$2} $3 \\dd $4$0", true)
body("lim", "\\lim_{${1:n} \\to ${2:\\infty}} $0", true)
body("lrp", "\\left( $1 \\right)$0", true, "\\left( \\right)")
body("lrb", "\\left[ $1 \\right]$0", true, "\\left[ \\right]")
body("lrc", "\\left\\{ $1 \\right\\}$0", true, "\\left\\{ \\right\\}")
body("lra", "\\left\\langle $1 \\right\\rangle$0", true, "\\left\\langle \\right\\rangle")
body("tt", "\\text{$1}$0", true)
body("mcal", "\\mathcal{$1}$0", true)
body("mbb", "\\mathbb{$1}$0", true)
body("mrm", "\\mathrm{$1}$0", true)

-- physics (and braket syntax for \bra \ket \braket)
body("||", "\\abs{$1}$0", false, "\\abs{}")
body("nrm", "\\norm{$1}$0", true)
body("<>", "\\expval{$1}$0", false, "\\expval{}")
body("dv", "\\dv{$1}{$2}$0", true)
body("pdv", "\\pdv{$1}{$2}$0", true)
sym("dd", "\\dd ", true)
body("ket", "\\ket{$1}$0", true)
body("bra", "\\bra{$1}$0", true)
body("brk", "\\braket{$1|$2}$0", true, "\\braket{a|b}")
body("kbr", "\\ketbra{$1}{$2}$0", true)
body("mel", "\\mel{$1}{$2}{$3}$0", true)
body("comm", "\\comm{$1}{$2}$0", true)
body("acomm", "\\acomm{$1}{$2}$0", true)
body("vb", "\\vb{$1}$0", true)
body("vu", "\\vu{$1}$0", true)
body("ord", "\\order{$1}$0", true)
body("evl", "\\eval{$1}_{$2}^{$3}$0", true)
sym("grad", "\\grad ", true)
sym("divg", "\\grad\\vdot ", true)
sym("curl", "\\curl ", true)
sym("lap", "\\laplacian ", true)
sym("Tr", "\\Tr", true)

-- functions get their backslash
for _, f in ipairs({ "sin", "cos", "tan", "cot", "sinh", "cosh", "tanh", "arcsin", "arccos", "arctan",
  "exp", "log", "ln", "det", "min", "max", "arg", "sup", "inf" }) do
  sym(f, "\\" .. f, true)
end

-- Greek: ;a \alpha ... ;v + letter for the var- forms
local greek = {
  a = "alpha", b = "beta", c = "chi", d = "delta", D = "Delta", e = "epsilon", ve = "varepsilon",
  f = "phi", vf = "varphi", F = "Phi", g = "gamma", G = "Gamma", h = "eta", i = "iota",
  k = "kappa", l = "lambda", L = "Lambda", m = "mu", n = "nu", o = "omega", O = "Omega",
  p = "pi", P = "Pi", r = "rho", vr = "varrho", s = "sigma", S = "Sigma", t = "tau",
  q = "theta", vq = "vartheta", Q = "Theta", u = "upsilon", x = "xi", X = "Xi",
  y = "psi", Y = "Psi", z = "zeta",
}
for k, name in pairs(greek) do
  sym(";" .. k, "\\" .. name)
end

-- accents after the symbol: xhat \hat{x}, ;adot \dot{\alpha}, xvec \vb{x}.
-- Only a lone letter or a Greek command takes one, so \ddot, \cdot and
-- \widehat typed by hand stay; xddot is \ddot{x}, not x\dot{d}.
local accentable = { ell = true, hbar = true, imath = true, jmath = true }
for _, name in pairs(greek) do accentable[name] = true end
local function accent_cond(line_to_cursor, matched, captures)
  local before = line_to_cursor:sub(1, #line_to_cursor - #matched):sub(-1)
  local cap = captures[1]
  if cap:sub(1, 1) == "\\" then
    if not accentable[cap:sub(2)] then return false end
  elseif before:match("[%a\\]") then
    return false
  end
  return require("mathzone").in_math()
end
for word, cmd in pairs({ hat = "hat", bar = "bar", dot = "dot", ddot = "ddot", til = "tilde", vec = "vb" }) do
  for k, pat in ipairs({ "(\\%a+)" .. word, "(%a)" .. word }) do
    table.insert(auto, s({ trig = pat, trigEngine = "pattern", wordTrig = false, snippetType = "autosnippet",
      priority = 1000 + 10 * #word + (k == 1 and 100 or 0), desc = "x" .. word .. " -> \\" .. cmd .. "{x}" },
      { f(function(_, snip) return "\\" .. cmd .. "{" .. snip.captures[1] .. "}" end) },
      { condition = accent_cond }))
  end
end

-- witharrows: \Arrow{why} at the end of a line of DispWithArrows
body("arw", "\\Arrow{$1}$0", true, "\\Arrow{}")

-- in prose: mk opens inline math, dm display math (.qmd/.md: $$, .tex: \[ \])
table.insert(auto, s({ trig = "mk", wordTrig = true, snippetType = "autosnippet", desc = "$ $" },
  { t("$"), i(1), t("$"), i(0) }, { condition = text_cond }))
table.insert(auto, s({ trig = "dm", wordTrig = true, snippetType = "autosnippet", desc = "display math" }, {
  f(function() return vim.bo.filetype == "tex" and "\\[" or "$$" end),
  t({ "", "\t" }), i(1), t({ "", "" }),
  f(function() return vim.bo.filetype == "tex" and "\\]" or "$$" end), i(0),
}, { condition = text_cond }))

-- Sized snippets: a number (or RxC) in the trigger sets the size, and the
-- space after it expands: pmat3x3, col4, cases3 in math; dwa6x2, ali4,
-- tab3x4, enum5, cols3, figs2 at the start of a line. Tab walks through
-- the cells row by row; an \Arrow{} left empty is removed when the
-- snippet is left.
local MAX = 30

-- LaTeX here: a .tex file or a {=latex} cell of a .qmd
local function latex_here()
  local ft = vim.bo.filetype
  return ft == "tex" or ft == "plaintex" or require("snippets_menu").filetype() == "tex"
end

local function sized_ok(captures)
  local r, c = tonumber(captures[2] or captures[1]) or 1, tonumber(captures[3] or "") or 1
  return r >= 1 and c >= 1 and r <= MAX and c <= MAX
end

local function math_sized(line_to_cursor, matched, captures)
  return sized_ok(captures) and math_cond(line_to_cursor, matched)
end

-- at the start of a line, in prose (or a {=latex} cell)
local function line_sized(line_to_cursor, matched, captures)
  local before = line_to_cursor:sub(1, #line_to_cursor - #matched)
  return sized_ok(captures) and before:match("^%s*$") ~= nil and require("mathzone").mode() == "text"
end

local function drop_empty_arrows(snip)
  local ok, from, to = pcall(snip.get_buf_position, snip)
  if not ok then return end
  vim.schedule(function()
    local lines = vim.api.nvim_buf_get_lines(0, from[1], to[1] + 1, false)
    local changed = false
    for k, line in ipairs(lines) do
      local new = line:gsub("%s*\\Arrow{%s*}", "")
      if new ~= line then lines[k], changed = new, true end
    end
    if changed then vim.api.nvim_buf_set_lines(0, from[1], to[1] + 1, false, lines) end
  end)
end

local function sized(trig, cond, build, desc, cleanup)
  table.insert(auto, s({ trig = trig, trigEngine = "pattern", wordTrig = false, snippetType = "autosnippet", desc = desc },
    { d(1, function(_, parent) return sn(nil, build(parent.captures)) end) },
    { condition = cond, callbacks = cleanup and { [-1] = { [events.leave] = drop_empty_arrows } } or nil }))
end

-- rows x cols cells: cell(r, c, n) gives the nodes of one cell (n: next
-- insert-node index); rows end with \\ and a new line
local function grid(nodes, rows, cols, cell, sep)
  local n = 1
  for r = 1, rows do
    table.insert(nodes, t("\t"))
    for c = 1, cols do
      local cn
      cn, n = cell(r, c, n)
      vim.list_extend(nodes, cn)
      if c < cols then table.insert(nodes, t(sep or " & ")) end
    end
    table.insert(nodes, r < rows and t({ " \\\\", "" }) or t({ "", "" }))
  end
  return n
end

local function slot(_, _, n) return { i(n) }, n + 1 end

local function env(name, rows, cols, cell, sep)
  local nodes = { t({ "\\begin{" .. name .. "}", "" }) }
  grid(nodes, rows, cols, cell or slot, sep)
  table.insert(nodes, t("\\end{" .. name .. "}"))
  table.insert(nodes, i(0))
  return nodes
end

-- matrices: (p|b|B|v|V)mat RxC, or just R for a square one
local MATRIX = { [""] = "matrix", p = "pmatrix", b = "bmatrix", B = "Bmatrix", v = "vmatrix", V = "Vmatrix" }
for _, pat in ipairs({ "(%a?)mat(%d+)x(%d+) ", "(%a?)mat(%d+) " }) do
  sized(pat, function(l, m, cap) return MATRIX[cap[1]] ~= nil and math_sized(l, m, cap) end, function(cap)
    local rows = tonumber(cap[2])
    return env(MATRIX[cap[1]], rows, tonumber(cap[3] or rows))
  end, "pmat3x3: a 3x3 matrix (b, B, v, V, or none for the delimiters)")
end
sized("col(%d+) ", math_sized, function(cap) return env("pmatrix", tonumber(cap[1]), 1) end, "col3: column vector")
sized("row(%d+) ", math_sized, function(cap) return env("pmatrix", 1, tonumber(cap[1])) end, "row3: row vector")
sized("id(%d+) ", math_sized, function(cap)
  return env("pmatrix", tonumber(cap[1]), tonumber(cap[1]), function(r, c, n) return { t(r == c and "1" or "0") }, n end)
end, "id3: identity matrix")
sized("diag(%d+) ", math_sized, function(cap)
  return env("pmatrix", tonumber(cap[1]), tonumber(cap[1]), function(r, c, n)
    if r == c then return { i(n) }, n + 1 end
    return { t("0") }, n
  end)
end, "diag3: diagonal matrix")
sized("cases(%d+) ", math_sized, function(cap)
  return env("cases", tonumber(cap[1]), 2, function(_, c, n)
    if c == 1 then return { i(n) }, n + 1 end
    return { t("\\text{if } "), i(n) }, n + 1
  end)
end, "cases3: a function by cases")
sized("sys(%d+) ", math_sized, function(cap)
  local nodes = { t({ "\\left\\{", "" }) }
  vim.list_extend(nodes, env("aligned", tonumber(cap[1]), 2, function(_, c, n)
    return { t(c == 2 and "= " or ""), i(n) }, n + 1
  end, " &"))
  table.remove(nodes) -- the i(0) of the aligned block
  table.insert(nodes, t({ "", "\\right." }))
  table.insert(nodes, i(0))
  return nodes
end, "sys3: system of equations")

-- DispWithArrows, R lines x C columns (dwa6 = 6x2). With 2 columns it's a
-- derivation: the left side on the first line, "= …" on every line.
for _, pat in ipairs({ "dwa(%d+)x(%d+) ", "dwa(%d+) " }) do
  sized(pat, line_sized, function(cap)
    local rows, cols = tonumber(cap[1]), tonumber(cap[2] or "2")
    local derivation = cols == 2
    local nodes = {}
    local qmd = not latex_here()
    if qmd then table.insert(nodes, t({ "```{=latex}", "" })) end
    table.insert(nodes, t({ "\\begin{DispWithArrows}[displaystyle, format=" .. ("l"):rep(cols) .. "]", "" }))
    local n = 1
    for r = 1, rows do
      table.insert(nodes, t("\t"))
      for c = 1, cols do
        if derivation and c == 1 then
          if r == 1 then table.insert(nodes, i(n)); n = n + 1 end
          table.insert(nodes, t(r == 1 and " &= " or "   &= "))
        elseif derivation then
          table.insert(nodes, i(n)); n = n + 1
        else
          table.insert(nodes, i(n)); n = n + 1
          if c < cols then table.insert(nodes, t(" & ")) end
        end
      end
      if r < rows then
        table.insert(nodes, t(" \\Arrow{"))
        table.insert(nodes, i(n)); n = n + 1
        table.insert(nodes, t({ "} \\\\", "" }))
      else
        table.insert(nodes, t({ "", "" }))
      end
    end
    table.insert(nodes, t("\\end{DispWithArrows}"))
    if qmd then table.insert(nodes, t({ "", "```" })) end
    table.insert(nodes, i(0))
    return nodes
  end, "dwa6x2: DispWithArrows, 6 lines, 2 columns", true)
end

-- align, N lines: .tex align with a label; .qmd $$ aligned $$ {#eq-}
sized("ali(%d+) ", line_sized, function(cap)
  local rows = tonumber(cap[1])
  local cell = function(_, c, n) return { t(c == 2 and "= " or ""), i(n) }, n + 1 end
  local nodes = {}
  if latex_here() then
    table.insert(nodes, t({ "\\begin{align}", "" }))
    local n = grid(nodes, rows, 2, cell, " &")
    table.remove(nodes) -- end of the last row: put the label there
    vim.list_extend(nodes, { t(" \\label{eq:"), i(n), t({ "}", "\\end{align}" }), i(0) })
  else
    table.insert(nodes, t({ "$$", "\\begin{aligned}", "" }))
    local n = grid(nodes, rows, 2, cell, " &")
    vim.list_extend(nodes, { t({ "\\end{aligned}", "$$ {#eq-" }), i(n), t("}"), i(0) })
  end
  return nodes
end, "ali4: aligned equations, 4 lines")

-- tables: tab RxC = R body rows and C columns, plus a header row
sized("tab(%d+)x(%d+) ", line_sized, function(cap)
  local rows, cols = tonumber(cap[1]), tonumber(cap[2])
  local nodes = {}
  if latex_here() then
    vim.list_extend(nodes, { t({ "\\begin{table}[htbp]", "\t\\centering", "\t\\caption{" }), i(1),
      t({ "}", "\t\\label{tab:" }), i(2),
      t({ "}", "\t\\begin{tabular}{" .. ("c"):rep(cols) .. "}", "\t\t\\toprule", "" }) })
    local n = 3
    local function rowline(k)
      table.insert(nodes, t("\t\t"))
      for c = 1, cols do
        table.insert(nodes, i(n)); n = n + 1
        if c < cols then table.insert(nodes, t(" & ")) end
      end
      table.insert(nodes, t({ " \\\\", "" }))
      if k == 0 then table.insert(nodes, t({ "\t\t\\midrule", "" })) end
    end
    for k = 0, rows do rowline(k) end
    vim.list_extend(nodes, { t({ "\t\t\\bottomrule", "\t\\end{tabular}", "\\end{table}" }), i(0) })
  else
    local n = 1
    local function rowline()
      table.insert(nodes, t("| "))
      for c = 1, cols do
        table.insert(nodes, i(n)); n = n + 1
        table.insert(nodes, t(c < cols and " | " or " |"))
      end
      table.insert(nodes, t({ "", "" }))
    end
    rowline()
    table.insert(nodes, t({ "|" .. ("---|"):rep(cols), "" }))
    for _ = 1, rows do rowline() end
    vim.list_extend(nodes, { t({ "", ": " }), i(n), t(" {#tbl-"), i(n + 1), t("}"), i(0) })
  end
  return nodes
end, "tab3x4: table, 3 rows and 4 columns (+ header)")

-- lists
for _, kind in ipairs({ { "item", "itemize", "- " }, { "enum", "enumerate", "1. " } }) do
  sized(kind[1] .. "(%d+) ", line_sized, function(cap)
    local nodes = {}
    local tex = latex_here()
    if tex then table.insert(nodes, t({ "\\begin{" .. kind[2] .. "}", "" })) end
    for k = 1, tonumber(cap[1]) do
      table.insert(nodes, t(tex and "\t\\item " or (kind[3] == "1. " and k .. ". " or kind[3])))
      table.insert(nodes, i(k))
      table.insert(nodes, t({ "", "" }))
    end
    if tex then table.insert(nodes, t("\\end{" .. kind[2] .. "}")) else table.remove(nodes) end
    table.insert(nodes, i(0))
    return nodes
  end, kind[1] .. "5: " .. kind[2] .. " with 5 items")
end

-- Quarto layouts: N columns, N figures side by side
sized("cols(%d+) ", function(l, m, cap) return not latex_here() and line_sized(l, m, cap) end, function(cap)
  local k = tonumber(cap[1])
  local nodes = { t({ ":::: {.columns}", "" }) }
  for c = 1, k do
    vim.list_extend(nodes, { t({ ('::: {.column width="%d%%"}'):format(math.floor(100 / k)), "" }), i(c), t({ "", ":::", "" }) })
  end
  vim.list_extend(nodes, { t("::::"), i(0) })
  return nodes
end, "cols3: three columns")
sized("figs(%d+) ", function(l, m, cap) return not latex_here() and line_sized(l, m, cap) end, function(cap)
  local k = tonumber(cap[1])
  local nodes = { t("::: {#fig-"), i(1), t({ " layout-ncol=" .. k .. "}", "" }) }
  local n = 2
  for c = 1, k do
    local sub = string.char(96 + c)
    vim.list_extend(nodes, { t("!["), i(n), t("]("), i(n + 1, "images/"), t("){#fig-"), rep(1), t({ "-" .. sub .. "}", "" }) })
    n = n + 2
  end
  vim.list_extend(nodes, { t({ "", "" }), i(n, "Caption."), t({ "", ":::" }), i(0) })
  return nodes
end, "figs2: two figures side by side")

-- annotations (phuannotate): ring a term, a note with an arrow to it;
-- the name (a1, a2...) is picked for you
local function next_name()
  local top = 0
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    for k in line:gmatch("\\emark%b[]{a(%d+)}") do top = math.max(top, tonumber(k)) end
    for k in line:gmatch("\\emark{a(%d+)}") do top = math.max(top, tonumber(k)) end
  end
  return "a" .. (top + 1)
end
for trig, cmd in pairs({ ann = "enote[${2:above}]", anm = "emargin" }) do
  table.insert(auto, s({ trig = trig, wordTrig = true, snippetType = "autosnippet",
    desc = trig == "ann" and "ring a term, a curved arrow to a note" or "ring a term, a note in the margin" },
    { d(1, function()
      local name = next_name()
      return sn(nil, parse(nil, "\\emark{" .. name .. "}{${1}}\\" .. cmd:gsub("%${2", "${3") ..
        "{" .. name .. "}{${2}}"))
    end), i(0) }, { condition = math_cond }))
end

return {}, auto
