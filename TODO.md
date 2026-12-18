TODO
===

Ongoing
---

- Verifier memory leaks
- Ecrire des tests unitaires
- Ecrire des tests UI
- Mettre des bulles d'aide sur les different controles
- Ecrire une documentation
- Garder le programme suffisamment intuitif pour n'avoir besoin ni de l'un ni de l'autre
- Ameliorer le temps de demarrage
- Lorsque le cache est corrompu, on a des erreurs bizarres, et sigbus
- Garder tous nos include dans les unités de compilation, éviter les include cachés afin de mieux cerner les
include circulaires et la "feature envy", creer un header spécial d'include si on a besoin d'exposer des
fonctionnalités sous forme de librairie éventuellement.

Bugs
---

- [x] 1star.gif plante le cache_add
- [x] Hash coucal plante pour les caracteres superieurs a 128
- [x] Le listing de sites a gauche apparait une fois sur deux, sans bugs lancé par NSZombieObjects
- [x] Le listing fait appraitre grabag deux fois de suite au lieu de teletype.com
- [ ] Il reste des fuites de mémoire
- [x] Apres avoir cliqué sur STOP, appuyer sur download ne fait rien
- [ ] le robots.txt de perdu.com n'est pas téléchargé
- [x] Mettre un téléchargement en pause on ne peut pas appuyer sur play si on a arreté un téléchargement avant.
- [x] Télécharger "livre-c.gitlab.io" dit url invalide, rajouter https:// avant lance le téléchargement, cliquer sur arreter dit "URL" invalide et affiche https://livre-c.gitlab.io dans le listing
- [x] Reessayer de lancer un téléchargement dit url nvalide en boucle ensuite...
- [ ] Taper livre-c.gitlab.io ne télécharge rien au lieu de https://livre-c.gitlab.io
- [x] Sur grabag.free.fr on peut pas dérouler un dossier tant qu'un téléchargement est en cours (fix : trop de reloadData)
- [ ] Demarrer un telechargement d'un autre site quand un autre est en pause semble faire planter, desactiver le textfield ?
- [ ] Sur theoldnet.com, un fichier html.tmp s'affiche comme complété alors qu'il n'est pas encore téléchargé
- [x] Corruption de données dans les statistiques de téléchargement
- [ ] Plein de warnings quand on ouvre une webview
- [ ] Redémarrer le télechargement laisse un fichier dans le backing : Certains fichiers peuvent apparaitre deux fois dans l'outline, surement si ils existaient deja sur le disque dur et qu'ils ont été trouvés a nouveau par le parsing. Arrive pour un .zip qui se trouve transformé en dossier et qu'il n'esgt pas possible de facilement supprimmer. Chercher "Unable to save file"
- [x] Dans notre WKWebView, si on clicque sur un lien qui mène à un dossier, tester <dossier>/index.html au lieu de simplement ne rien faire, permet de naviguer de l'index httrack vers les divers sites.
- [ ] En clonant grabag.free.fr, le lien vers Forums ne provoque pas de navigation.
- [ ] www.rires et chansons affiche favicon.ico et favicon.html, le listing ne met pas a jour les renommages

Taches
---

- [x] Faire que le CmakeLists genere une APP cocoa
- [x] ... avec des tests
- [x] ... qui fonctionnent y compris en mode UI
- [x] Avoir une target dependant de httrack ouvrant une fenetre simple
- [x] ... résoudre le bug de double declaration d'enum HTTP_STATUS_OK
- [x] Avoir une version la plus retrocompatible possible (10.6)
- [x] Avoir une invite d'url qui lance la copie d'un site
- [x] Message d'erreur quand url non trouvée, url vide, etc.
- [ ] ... Remettre le focus sur la barre d'URL quand ca arrive.
- [x] Changer le sous titre de la fenetre une fois la copie lancée
- [x] ... Afficher l'avancement en pourcentage à coté
- [ ] ... Ne pas le faire quand le site est vide, ou quand un seul fichier est téléchargé
- [x] Empecher que l'UI freeze quand on lance une copie
- [x] ... Griser le bouton pendant que le telechargement est en cours
- [x] ... Mettre un bouton de pause lors du telechargement
- [x] ... Avoir un feedback qu'une copie est en cours
- [x] ... Quitter l'application proprement avec des handlers de sortie
- [x] ... Quand la fenetre associée est fermée, arrêter le thread de copie (?)
- [x] ...... Avoir un systeme de background worker qui continue la copie meme quand le programme est arrêté et qui s'y reconnecte quand le programme est redémarré ? https://developer.apple.com/documentation/foundation/nsconnection + https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/DistrObjects/Concepts/connections.html - https://developer.apple.com/documentation/backgroundassets/badownloaderextension-qwaw pour macos 10.13 > Voir aussi les status bar https://developer.apple.com/documentation/appkit/nsstatusbar + https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/StatusBar/StatusBar.html
- [ ] ......... Creer une seconde application et l'inclure en tant que plugin (< macos 10.6)
- [ ] ......... Pour les version modernes, utiliser Target template "Background Download" (non)
- [x] ......... Plus simplement il existe [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory]
- [x] ............ Ne lancer le StatusItem que si un téléchargement est en cours.
- [x] Afficher hts_stat_struct update
- [ ] ... Afficher les warnings, les infos et les erreurs
- [ ] ...... Pouvoir choisir le niveau d'erreur qu'on souhaite
- [ ] ......... En amont.
- [ ] ......... Pendant le mirror.
- [x] Autocompletion avec sites deja existants <https://developer.apple.com/library/archive/samplecode/SearchField/Introduction/Intro.html#//apple_ref/doc/uid/DTS10004112-Intro-DontLinkElementID_2>
- [ ] ... Elle se comporte bizarrement, prendre exemple du tagging dans le finder.
- [ ] Avoir un feedback des pages copiées
- [ ] ... Chercher le listing des pages dans httrack plutot que lister l'arborescence, dans hts-cache/old.zip a priori
- [x] ... Afficher une barre d'avancement de telechargement
- [x] ...... Sur les fichiers
- [x] ...... Sur les dossiers
- [x] ......... Qui se mette a jour en meme temps que les fichiers sous jacents progressent
- [ ] ............ En tenant en compte de la taille totale pour mesurer la contribution de chaque fichier a l'avancement
- [x] ... Afficher immediatement un site dans l'arbo quand on commence un téléchargement
- [ ] ... Afficher en rouge les 404, 50x
- [ ] ...... Afficher un tooltip et un texte pour l'erreur en question.
- [ ] ...... Maintenir un cache par site web pour ne pas perdre cette info au redemarrage
- [x] ... Pouvoir détacher du NSDrawer ces statistiques avec un bouton dédié
- [x] ...... N'afficher ce bouton que lorsque les statistiques sont visibles
- [x] ... Pouvoir changer l'orientation du splitview
- [ ] Tester Crackman.TTF si Crackman.ttf n'est pas trouvé
- [x] Avoir un bouton pour cacher sidebar <https://developer.apple.com/videos/play/wwdc2020/10104/?time=835> <https://stackoverflow.com/questions/54870957/nssplitviewcontroller-nssplitviewitem-support-in-xibs> On Utilisera un NSDrawer pour < big sur, et un NSSplitViewController pour apres
- [x] Sauvegarder le listing dans le dossier user plutot que l'endroit de l'executable.
- [x] Avoir un listing de sites copiés
- [x] ... Afficher l'avancement de chaque recopie
- [x] ...... Afficher la progression sur le dossier en fonction de ss enfants
- [ ] ......... Prendre en compte la taille reelle des enfants 
- [x] ... Faire en sorte que ce listing se mette a jour en temps reel
- [x] ... Le listing doit se faire sur un thread different
- [~] ... L'avancement ne doit pas s'afficher quand le fichier est totalement téléchargé
- [x] Avoir une icone a coté de chaque nom de site (favicon)
- [x] ... Pour le cas où on a plusieurs sites, n'afficher que l'icone maitresse
- [x] ...... Modifier httrack pour qu'il s'en charge de la meme façon qu'il le fait avec robots.txt
- [x] ... L'afficher aussi sur un démarrage à froid.
- [x] ... L'afficher dans les stats ainsi que le nom du projet en cours de téléchargement.
- [ ] ...... Si pas de favicon afficher le texte collé au bord, decaler seulement si il y'a favicon
- [ ] ... Prendre en compte les formats plus recents: 
- [ ] ...... Legacy Internet Explorer (IE5–IE10) : <link rel="shortcut icon" href="/favicon.ico" type="image/x-icon">
- [ ] ...... HTML 5 : <link rel="icon" type="image/png" sizes="96x96" href="/favicon-96x96.png">
- [ ] ...... Apple touch icon : <link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png">
- [ ] ...... Media query : <link rel="icon" href="/favicon-light.png" media="(prefers-color-scheme: light)">
- [ ] ...... Webmanifest : <link rel="manifest" href="/manifest.webmanifest"> (parser JSON)
- [ ] ...... Microsoft Windows (IE10/11 & Legacy Edge Tiles) : <meta name="msapplication-TileImage" content="/mstile-144x144.png">
- [ ] ......... Parser browserconfig.xml
- [ ] ...... Inline svg : <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://w3.org' viewBox='0 0 100 100'><circle cx='50' cy='50' r='50' fill='%23ff0000'/></svg>">
- [ ] ...... Inline Emoji : <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://w3.org' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🚀</text></svg>">
- [ ] ...... Base 64 : <link rel="icon" type="image/png" href="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==">
- [ ] ...... Blank / Suppress Browser /favicon.ico 404 Request : <link rel="icon" href="data:,">
- [ ] ...... Javascript added ison : document.querySelector("link[rel~='icon']").href = '/icon.png'
- [ ] ...... HTTP header icon pour les non HTML (PDF) : Link: </favicon.ico>; rel="icon"; type="image/x-icon"
- [ ] Avoir un apercu de chaque item
- [ ] ... vue maitresse pour les dossiers
- [x] ... image pour image
- [x] ...... ouvrir l'image dans la zone d'apercu
- [ ] ...... pouvoir zoomer et dezomer sur l'image
- [ ] ......... Avec un controle idoine
- [ ] ......... Avec pinch gesture
- [ ] ... video pour video
- [ ] ...... pouvoir lancer la video
- [ ] ...... ouvrir la video dans un programme externe (quicktime, vlc...)
- [x] ... Vebview pour page
- [x] ...... Pouvoir naviguer en avant et en arriere dans le webview
- [ ] ...... Afficher la cible des liens dans la barre de status
- [ ] ...... Ne pas télécharger les ressources non locales en option, ou une popup qui le demande si ressources externes sont detectees
- [x] ... TextField pour du texte
- [ ] ...... Si JSON, CSV ou XML détecté, proposer coloration syntaxique
- [ ] ...... Pouvoir zoomer le texte
- [ ] ... Pour une archive en proposer une vue interne
- [ ] ...... Pouvoir extraire le contenu de l'archive
- [ ] ...... Pouvoir y mettre des choses
- [ ] Avoir un listing de liens externes référencés par les diverses pages
- [x] Commencer a télécharger le favicon du site pour y associer une icone
- [x] En proposer une vue arborescente comme dans un arbre FTP
- [ ] Montrer le nombre d'octets telechargés par page comme dans le process monitor app, en vue tableau.
- [ ] S'assurer que le site web puisse s'imprimmer correctement. L'option "imprimer" ou "exporter en PDF" doit donner une vue qui fasse sens ?
- [ ] Produire nous meme un PDF a partir de chaque page <https://developer.apple.com/documentation/webkit/wkwebview/createpdfwithconfiguration:completionhandler:?language=objc>
- [ ] Faire une maquette avec une grosse barre d'url en haut
- [ ] Poposer un backend via nc pour naviguer sur le site en local et aussi proposer un site de test pour tester lle la lib fonctionne bien. il y a egalement htsserver.
- [ ] Pousser la retrompatibilité derrière big sur ? <https://github.com/devernay/xcodelegacy> <cocotron.org>
- [ ] ... Ajout dlcompat pour les versions anterieures a 2003 https://github.com/cooljeanius/dlcompat-20030629
- [x] Ajouer un drop down d'urls deja entrées dans le passé
- [x] ... Pouvoir éditer cette liste
- [ ] ... Avoir une option incognito pour ne jamais enregistrer cette info
- [ ] Afficher la date de modification du fichier depuis loop sback->lnk->send_too
- [ ] ... Pouvoir trier les pages du site par ordre de modification
- [ ] Donner une version réparé du site à coté d'une version non touchée
- [ ] ... Si on cherche Crackman.ttf, rechercher aussi Crackman.TTF et CRACKMAN.TTF
- [ ] ... Si on detecte un encodage utf essayer un encodage non utf, et vice versa
- [ ] ... Convertir une url de type file:// vers une url en ligne, sans doute etourderie
- [ ] ... Signaler les modifications faites
- [ ] ... Permettre de verifier si les liens externes ne sont pas en fait des liens internes mais devenus morts suite a un changement de domaine. Ajouter une verification de type garde-fou pour les URL externes tres generiques.
- [ ] Afficher en temps reel les liens trouvés sur chaque page
- [x] Permettre d'afficher la version locale du site d'un clic
- [ ] Implementer le NSPasteboard protocol pour glisser deposer des sites vers le finder.
- [ ] Dans le listing de pages, pouvoir en modifier ou ajouter pour forcer le telechargement
- [ ] Pouvoir exporter l'arborescence d'un site sous forme de json ou de graphe
- [x] Afficher une notification bureau quand le site a fini de se télécharger
- [x] Pouvoir mettre en pause et arrêter un téléchargement
- [ ] ... Meme pour les gros téléchargements déjà lancés
- [ ] ...... Fermer la socket si le serveur supporte le téléchargement partiel et faire un téléchargement partiel le cas échéant.
- [ ] Creer une fenetre separée pour lancer un nouveau telechargement ? Peut etre simpliste qui contient un simple textView et a l'aspect d'un crayon
- [ ] Ajouter des settings
- [x] ... Le dossier où on veut faire le mirroir
- [ ] ...... Au redemarrage les sites deja copiés devraient continuer à s'afficher
- [x] ... La liste des autocompletions
- [x] ...... Qu'on peut modifier
- [x] ...... Qu'on peut prune
- [ ] ... Le nombre de sockets paralleles
- [ ] ...... Implémenter un systeme qui s'adapte au site web si il est incapable de tenir la charge.
- [ ] ... Si on veut activer le mode "telecharger le HTML avant le contenu image, video, etc." de httrack
- [ ] ... Implementer nous meme un systeme qui privilegie le contenu léger ou bien le contenu lourd?
- [x] ... Pour effacer tous les setting sauf les autocompletions
- [x] ...... Lui mettre une couleur rouge pour souligner la destructivité
- [ ] Avoir une vue simpliste avec juste une barre de progression
- [ ] Pouvoir drag et drop une url (page web safari?) sur la fenetre, ou coller du texte
- [ ] Si on veut telecharger tous les PDF d'une page, separer visiblement les liens d'une certine arborescence d'une autre, et mettre un bouton "telecharger tout d'une arborescence" dans le outliner.
- [ ] Utiliser NSdocument pour representer la copie d'un site? D'un reseau de sites interconnecté ? Permettrait undo/redo et icloud. Avoir un panel de sites visibles dans "fenetres" et pouvoir en ouvrir plusieurs.
- [ ] Utilise NSDocument pour MyContentPreview de sorte a pouvoir afficher differents previews de differents fichiers.
- [ ] Pouvoir customiser en profondeur l'apparence du site avant de l'imprimer en pdf, afficher les images d'un dossier en mosaique par exemple.
- [ ] Ajouter un pont vers AppleScript
- [x] ajouter un service de type texte qui permette de telecharger l'URL selectionnee dans safari ou n'importe ou
- [ ] Interface experte qui permette de télécharger plusieurs sites en meme temps, et de modifier les réglages
- [ ] ... avoir une interface qui extraye tous les liens d'un corpus et permette d'en télécharger plusieurs
- [ ] ...... extraire les liens depuis les images
- [ ] ... implementer dans httrack une limite de sockets par domaines plutot que globale pour permettre les telechargements paralelles
- [ ] ...... pouvoir changer en live la limite de sockets avant de lancer le telechargement
- [ ] ...... afficher des statistiques de santé du serveur (geolocalisation, latence, traceroute?)
- [ ] ...... diminuer ou augmenter en live le nombre de sockets, la vitesse, etc. en fonction de la santé du serveur
- [ ] Pouvoir modifier les regles de téléchargement avant le lancement
- [ ] ... Aussi pendant le lancement
- [ ] Afficher une barre de progression dans l'icone comme pour la stack de telechargement de safari
- [ ] Idem pour l'icone de la toolbar qui ouvre un panel
- [ ] Utiliser PaperKit pour montrer comment les pages sont liées entre elles avec des fleches, en mode Figma, afficher le contenu des pages avec webkit.
- [x] Faire que le panel de stats soit lié au bouton de la toolbar (qui reste actif tant que le panel est ouvert), ce bouton doit permettre de "toggle" le panel.
- [ ] ... N'activer le bouton de stats que lorsqu'un téléchargement est en cours
- [x] Quand dans l'outline on clique sur un fichier html, afficher la page (dans un panel, ou dans la vue principale?)
- [x] Quand dans l'outline on clique sur une image, afficher l'image (dans un panel, ou dans la vue principale?)
- [ ] Afficher toutes les images dans un CollectionLayout <https://developer.apple.com/documentation/appkit/nscollectionview>
- [ ] Ptoposer une collectionViewFlow ppour tout le contenu
- [ ] Quand dans l'outline on clique sur un dossier zip, afficher son contenu (dans un panel, ou dans la vue principale?)
- [x] Dans l'outline, a coté de chaque image en afficher une miniature
- [ ] Utiliser NsWorkBench pour ouvrir safari ou questionner les navigateurs disponibles <https://developer.apple.com/documentation/appkit/nsworkspace>
- [ ] NSSharing service qui compresse le site web et l'envoye par mail & autre.
- [ ] Utiliser le pasteboard pour automatiquement commencer une copie, aussi un service et pouvoir drag@drop
- [x] Ouvrir le dossier du site directement en cliquant dessus
- [x] Ca serait mieux de pouvoir faire ca via clic droit, un clic sur le dossier devrait ouvrir la vue maitresse.
- [ ] Afficher une vue maitresse au lieu de ca
- [ ] ... La vue maitresse affiche 
- [ ] ...... le nom du site majeur
- [ ] ......... Qu'on peut modifier si on a fait une faute de frappe.
- [ ] ...... son favicon
- [ ] ...... Son pourcentage d'avancement
- [ ] ...... la date de sa derniere mise à jour
- [ ] ...... Son ping
- [ ] ...... Une vue plus agreable de l'avancement des liens et telechargements que les listings du panel bas
- [x] ......... Une prévisualisation des pages
- [x] ............ Une reglette pour modifier la taille des vignettes
- [x] ............ Cette prévisualisation est liée a httrack et affiche la mise a jour en temps reel
- [ ] ............ Cliquer sur la previsualisation ouvre la page en plein (NSImageButton)
- [ ] ............... Un bouton de retour en arriere remet sur la vue maitresse
- [ ] .................. Au meme lieu que parti, avec la page selectionnée
- [ ] ... Un lien pour accéder au dossier dans finder
- [x] ... Une option de menu contextuel au lieu d'un simple clic pour aller dans le finder
- [ ] Afficher une webview pour se connecter sur le site et recuperer les cookies pour scrapper avec un sessionid valide
- [ ] Quand un dossier est supprimmé dans le finder, le répercuter dans la vue arborescente
- [ ] Retelecharger un site pour en faire un historique dans le temps
- [ ] Séparer l'app en deux, une HttrackMac et une WebLibrarian
- [ ] Se débarasser du MainSplitView pour adopter soit un drawer, soit un NSSplitViewController
- [x] ... Deplacer le projet outlines dans un drawer
- [x] ... Implementer SplitViewController pour les versions plus recentes
- [x] ... Mettre une option pour alterner entre les deux
- [x] ... Faire que l'affichage se mette à jour en temps réel
- [ ] ... Mettre les stats dans un panneau inspecteur sur big sur, ainsi que les diverses stats
- [ ] ... Recuperer les boutons
- [ ] ... Pouvoir aussi detacher le projects drawer
- [ ] Implementer NStreecontroller pour moderniser notre outline
- [ ] Dans le listing projet ne pas afficher l'icone, afficher l'avancement uniquement lorsq'il n'est pas a 100%
- [ ] Pouvoir drag & dropper toute une liste de sites dans l'outline
- [ ] ... Immediatement telecharger le favicon
- [ ] ... Enlever ceux que httrack ne juge pas comme etant des sites web
- [ ] Le bouton bleu lance tous les telechargements en meme temps
- [x] Par defaut télécharger chaque lien externe référencé sur les pages, mais juste cette page, ne pas télécharger tout le site
- [x] ... Créer un dossier idoine pour chaque "projet" de la sorte qui contiendrait son hts-cache 

Plus tard
---

Dans l'ordre se debarasser de NSOperation et utiliser pthread, 
adopter KVC pour apple scripting, ce ui permet d'utliser les bindng de
Tiger et Leopard avec leur NSController, puis autoLayout et NSSplitViewController,
implementer CoreData, remettre les NSOperation. Faire une verson tablette
avec UIKit, et une version Catalyst. Utiliser IKImageBrowserView

- [ ] Avoir un REPL (que faire en cas de decouverte de nouveaux liens)
- [ ] Migrer vers grand central dispatch avec la version SwiftUI pour le listing de sites et le telechargement
- [ ] Creer une version Mac Catalyst pour que l'App tourne sur iPad et MacBook
- [ ] Version compatible avec Rhapsody et compilable avec Interface Builder for Windows ?
- [ ] Afficher l'avancée des téléchargements
dans une status bar <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/StatusBar/StatusBar.html>
- [ ] Imprimer le site recopié, regrouper les pages en use seule vue ?
images séparées ? Version webview allégée (focus lecture).
- [ ] Implementer restoreState pour retablir l'application apres fermeture : <https://developer.apple.com/fr/videos/play/wwdc2026/289>
- [ ] Proposer une alternative plus moderne (storyboard? swift?_) <https://stackoverflow.com/questions/27807951/how-to-embed-a-custom-view-xib-in-a-storyboard-scene>
- [ ] Version téléphone. UIKit ? Catalyst ? SwiftUI pour version universelle ? Optionnel
- [ ] App Clip ? Widget ?

Quant a Httrack
---
- [ ] Eliminer strcpybuff() et tout le systeme autour, utiliser ssprintf partout.
- [x] Telecharger automatiquement favicon en meme temps que robots.txt.
- [ ] ... Prendre en compte les formats plus recents: 
- [ ] ...... Legacy Internet Explorer (IE5–IE10) : <link rel="shortcut icon" href="/favicon.ico" type="image/x-icon">
- [ ] ...... HTML 5 : <link rel="icon" type="image/png" sizes="96x96" href="/favicon-96x96.png">
- [ ] ...... Apple touch icon : <link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png">
- [ ] ...... Media query : <link rel="icon" href="/favicon-light.png" media="(prefers-color-scheme: light)">
- [ ] ...... Webmanifest : <link rel="manifest" href="/manifest.webmanifest"> (parser JSON)
- [ ] ...... Microsoft Windows (IE10/11 & Legacy Edge Tiles) : <meta name="msapplication-TileImage" content="/mstile-144x144.png">
- [ ] ......... Parser browserconfig.xml
- [ ] ...... Inline svg : <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://w3.org' viewBox='0 0 100 100'><circle cx='50' cy='50' r='50' fill='%23ff0000'/></svg>">
- [ ] ...... Inline Emoji : <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://w3.org' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🚀</text></svg>">
- [ ] ...... Base 64 : <link rel="icon" type="image/png" href="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==">
- [ ] ...... Blank / Suppress Browser /favicon.ico 404 Request : <link rel="icon" href="data:,">
- [ ] ...... Javascript added ison : document.querySelector("link[rel~='icon']").href = '/icon.png'
- [ ] ...... HTTP header icon pour les non HTML (PDF) : Link: </favicon.ico>; rel="icon"; type="image/x-icon"
- [x] Conserver anciennes versions de pages telechargées.
- [ ] ... Conserver ces anciennes versions dans le cache zip en plus du systeme de fichiers.
- [ ] ... Ne conserver d'archive que si le fichier a changé.
- [ ] ...... En option archiver tout comme maintenant.
- [ ] Implementer une limite de sockets par domaines plutot que globale pour permettre les telechargements paralelles

Doc utilisées
---

- <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ProgrammingWithObjectiveC/WorkingwithBlocks/WorkingwithBlocks.html> Bouts de fonction a executer plus tard.
- <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Blocks/Articles/00_Introduction.html> doc
- <https://developer.apple.com/library/archive/documentation/General/Conceptual/ConcurrencyProgrammingGuide/OperationObjects/OperationObjects.html> Lancer un block en parellele, l'interrompre, etc.

Docs a utiliser
---

- Mettre en pause telechargement : <https://stackoverflow.com/questions/8113268/how-to-cancel-nsblockoperation>
- Cocoa Bindings : <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CocoaBindings/Concepts/HowDoBindingsWork.html>
- Evenements : <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/EventOverview/EventHandlingBasics/EventHandlingBasics.html> Faire que les boutons du menu fassent quelque chose
- Outline : <https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/OutlineView/OutlineView.html#//apple_ref/doc/uid/10000023i> Pour creer des arbres hierarchiques
- Settings : <https://developer.apple.com/documentation/foundation/accessing-settings-from-your-code?language=objc> acces depuis le code et observation
- Settings : <https://developer.apple.com/documentation/foundation/adding-a-settings-interface-to-your-app?language=objc> ajouter UI
- Mise a jour listing temps reel : <https://developer.apple.com/documentation/foundation/improving-performance-and-stability-when-accessing-the-file-system?language=objc> (File presenter & coordinator)
- Listing multithreadé : <https://developer.apple.com/documentation/foundation/nsfilecoordinator?language=objc>
- NSdocument : <https://developer.apple.com/documentation/appkit/nsdocument?language=objc>

