--[[
  theorem-classes.lua: the class form of theorem-like blocks, as the notes
  write them, works like Quarto's id form.

      ::: {.definition name="Compounding"}      ::: {#def-compounding}
      ...                                  ==   ## Compounding
      :::                                       ...
                                                :::

  Quarto turns only the id form (#thm-, #def-, #exr-...) into theorems;
  a .theorem/.definition/.exercise div without one is dropped to plain
  text. This filter gives each such div an id with the right prefix, so
  Quarto numbers and titles it (name="..." is the title) and the look
  styles it like any other. Proofs, remarks and solutions need nothing:
  Quarto reads their class form already.

  Runs at pre-ast (_extension.yml), before Quarto parses theorems.
--]]

local PREFIX = {
  theorem = "thm", proposition = "prp", lemma = "lem", corollary = "cor",
  conjecture = "cnj", definition = "def", example = "exm", exercise = "exr",
}

-- unique within the document, and across a book's chapters
local stem = pandoc.path.split_extension(pandoc.path.filename(quarto.doc.input_file or "doc"))
stem = stem:gsub("[^%w]+", "-")
local count = 0

return {
  {
    Div = function(el)
      if el.identifier ~= "" then return nil end
      for _, c in ipairs(el.classes) do
        if PREFIX[c] then
          count = count + 1
          el.identifier = ("%s-%s-%d"):format(PREFIX[c], stem, count)
          return el
        end
      end
    end,
  },
}
