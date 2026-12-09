; extends

[
  (atx_heading)
  (setext_heading)
] @heading.outer

(section) @section.outer

(paragraph) @paragraph.outer

(list_item) @listitem.outer

(fenced_code_block) @codeblock.outer

(fenced_code_block
  (code_fence_content) @codeblock.inner)
