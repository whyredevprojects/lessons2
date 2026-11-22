# text_sections

A layout for the text shell (`packages/text_shell`): a book's labelled,
nested, numbered sections. The reader shows each section's number and
label, indented by depth, and readers can hide them (the text then reads as
plain paragraphs); the home contents list the labelled sections, and
"Continue reading" names the section of the place.

An app whose book has a section structure passes
`SectionedTextLayout(hasLabels: true)` as the `layout` of
`textShellOverrides`. A book without one uses the shell's plain layout and
does not depend on this package.

See `CLAUDE.md` for its boundaries.
