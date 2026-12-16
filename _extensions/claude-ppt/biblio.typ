// Pandoc template partial: Quarto/Pandoc expands template variables and conditionals before Typst compilation.
// Load bibliography sources and options; the Typst package styles its unnumbered content-slide title.
// Without reference-section-title, Typst titles the bibliography in the document language.
$if(citations)$
$if(csl)$
#set bibliography(style: "$csl$")
$elseif(bibliographystyle)$
#set bibliography(style: "$bibliographystyle$")
$endif$
$if(bibliography)$
$if(suppress-bibliography)$
#show bibliography: none
$endif$
#bibliography(($for(bibliography)$"$bibliography$"$sep$,$endfor$), $if(reference-section-title)$title: [$reference-section-title$]$endif$)
$endif$
$endif$
