# study_guide

The study guide view for the text shell (`packages/text_shell`): a
teacher's study guides of Shaar HaYichud beside the book's text. The top of the reader keeps the original text; the rest is
the study guide of the chapter for the playing class, scrolling on its
own, highlighting where the class is, and playing the class from any
block's moment.

The guides are published by shaar-hayichud-sections under
`/data/v1/study/`, in their public edition: the series whose teacher
allowed publication (Rabbi Walters' today), and the advanced series (Rabbi
Markel's), listed in an index of their own and shown only once a reader
unlocks them. The app reads them with the published `shaar_hayichud_data`
models and caches them in its own box.

An app adds `StudyGuidePlugin(source: PublishedStudySource(...))` to the
`plugins` of `textShellOverrides`. An app can make the guides itself with a
`StudySource` of its own, or a `LibraryStudySource` when it has many books.

With "Study guide view" on in the reading options and a guide for the
chapter, the reader's body splits: the text above (a third, by default)
and the guide below on phones, the guide on the left and the text on the
right on wide screens, with a draggable divider. The guide is a lazy list
(sections, passages with their translation phrase by phrase, the class's
blocks drawn by kind) that follows the class block by block, pauses while
the reader scrolls it ("Now playing" brings it back), and plays the class
from any block's play button. A class that talks a while before the
first block the guide has of it shows where it starts above that block,
as the text does above the class's first line. Optionally ("Keep text and guide
together", or the chain link on the divider), scrolling one pane brings
the other to the same passage. See `CLAUDE.md` for its boundaries and
`docs/study-guide-view.md` for the design.
