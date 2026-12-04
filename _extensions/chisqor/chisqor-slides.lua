-- Chisqor revealjs filters
--  * Level-1 headings (# Section) become section dividers with the logo and a
--    teal rule, as in the Beamer and PowerPoint templates.
--  * A closing copyright slide is appended. Turn it off with `copyright-slide: false`.

local COPYRIGHT_PARAS = {
  "All property rights and copyright are reserved.",
  "This presentation contains proprietary data, information, and materials developed by Chisqor for " ..
    "dedicated use only and may not be communicated, copied, reproduced, distributed, published, or " ..
    "cited, in whole or in part, without the prior written consent of Chisqor. Where explicit written " ..
    "permission has been granted, appropriate attribution must be included, followed by " ..
    "\u{201C}by courtesy of Chisqor\u{201D}.",
  "Any unauthorized use or infringement of these materials may give rise to legal action and claims " ..
    "for damages, without prejudice to any other rights of Chisqor, including rights relating to " ..
    "patents, trademarks, or other forms of intellectual property protection.",
}

local function html_escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local section_count = 0

function Header(el)
  if not quarto.doc.is_format("revealjs") or el.level ~= 1 then
    return nil
  end
  section_count = section_count + 1
  el.classes:insert("chisqor-section")
  el.attributes["data-section-number"] = tostring(section_count)
  return {
    el,
    pandoc.RawBlock("html",
      '<div class="chisqor-section-art">' ..
      '<img class="chisqor-section-logo" src="chisqor-logo.png" alt="">' ..
      '<span class="chisqor-section-rule"></span>' ..
      '</div>' ..
      '<p class="chisqor-section-number">Section ' .. section_count .. '</p>'),
  }
end

function Pandoc(doc)
  if not quarto.doc.is_format("revealjs") then
    return doc
  end
  local cs = doc.meta["copyright-slide"]
  local off = (cs == false) or (cs ~= nil and pandoc.utils.stringify(cs) == "false")
  if off then
    return doc
  end
  local paras = {}
  for _, p in ipairs(COPYRIGHT_PARAS) do
    table.insert(paras, "<p>" .. html_escape(p) .. "</p>")
  end
  doc.blocks:insert(pandoc.Header(2, {}, pandoc.Attr("chisqor-copyright", { "chisqor-copyright-slide" })))
  doc.blocks:insert(pandoc.RawBlock("html",
    '<img class="chisqor-copyright-logo" src="chisqor-logo.png" alt="Chisqor Consulting Ltd">' ..
    '<p class="chisqor-copyright-title">Copyright \u{00A9} Chisqor, ' .. os.date("%Y") .. '</p>' ..
    '<div class="chisqor-copyright-text">' .. table.concat(paras) .. '</div>'))
  return doc
end
