-- Reduce a revealjs deck to its slide titles (##) plus the content of
-- their {.notes} divs. Used by scripts/notes-pdf.sh.

function Pandoc(doc)
  -- citations: keep the literal "@key" text, no bibliography needed
  doc = doc:walk { Cite = function(c) return c.content end }

  local out = pandoc.Blocks { pandoc.Header(1, doc.meta.title or {}) }
  local slide = 1   -- the title slide is slide 1 in revealjs numbering
  local untitled    -- index in `out` of a "## {.center}" slide without text

  local function title(n, inlines)
    -- plain text: emphasis inside an already bold heading looks off
    return pandoc.Header(2, n .. '. ' .. pandoc.utils.stringify(inlines))
  end

  for _, b in ipairs(doc.blocks) do
    if b.t == 'Header' and b.level == 2 then
      slide = slide + 1
      out:insert(title(slide, b.content))
      untitled = #b.content == 0 and #out or nil
    elseif b.t == 'Header' and b.level == 3 and untitled then
      -- ponytail: an empty ## takes its title from the first ### below it
      out[untitled] = title(slide, b.content)
      untitled = nil
    else
      -- wrap in Blocks so a top-level notes div is visited too
      pandoc.Blocks { b }:walk { Div = function(d)
        if d.classes:includes('notes') then
          -- keep the line breaks as typed in the notes
          out:extend(d.content:walk { SoftBreak = pandoc.LineBreak })
        end
      end }
    end
  end
  return pandoc.Pandoc(out)
end
