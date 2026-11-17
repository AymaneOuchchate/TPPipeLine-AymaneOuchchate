# Captures Jenkins

Capturer la vue des étapes, la fin du journal avec `Finished: SUCCESS`,
les résultats JUnit et le JAR archivé après une exécution réelle.

Les captures doivent indiquer leur contexte : une exécution depuis un dépôt Git
local valide la pipeline, tandis qu'une exécution depuis GitHub valide également
l'accès au dépôt distant. Ne pas présenter une compilation Maven seule comme
une exécution Jenkins.
