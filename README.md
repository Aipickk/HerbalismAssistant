# Herbalism Assistant

**For World of Warcraft: Forever.** A small window that tells you where to gather herbs to level Herbalism from 1 to 300, which herbs give points at your skill, what each herb gives and where it grows, the herbs of your zone, which gear helps, and the color of a herb right in its tooltip.

## Features

- Detects your Herbalism skill and shows the current step of the route: where to gather for your faction and how many points are left.
- Lists the herbs of the step zones that give points at your skill, with their color (orange, yellow, green), best first.
- Shows your effective skill (your skill plus the bonus of your gear) when you have a bonus.
- **Your herbalism gear**: the herbalism gloves you wear and the next upgrade you can get at your level, with where to get it.
- Reminds you to train the next rank when you reach it, with the Herbalism trainers of your faction.
- **Tauren**: reminds you that in Forever, Cultivation no longer adds +15 Herbalism: it grows a copy of a nearby herb that you can gather even without the skill it needs (3 sec cast, 15 min cooldown).
- **Herbs tab**: all 32 kinds of herbs, from Peacebloom to Black Lotus and the new Demonsage and Marefoil of Mount Hyjal, with the skill they need and when they turn yellow, green and gray, what they give (herb, seeds, the new Scarce materials and the Death Lotus of Demonsage and Marefoil, with their chance, and the 1 to 3% bonus Black Lotus of the high-level herbs), where they grow (near trees, on hills, under water...) and the zones with the most herbs. Your color for each herb is next to its name.
- **Here tab**: the herbs of the zone you are in (47 zones, dungeons included), with how many Wowhead found on its map and their color for you. A drop-down list lets you pick any other zone.
- **Gear tab**: every herbalism item your faction can get (Apothecary Gloves, Herbalist's Gloves, Bog Pickers, the three gloves enchantments, the Death Lotus, Goldthorn Tea, Wild Harvest, the Incense Candle and the two camp blueprints), with its bonus, the level or skill it needs, where to get it (vendor and zone, monster with zone and level, quest with zone and level) and whether you have it. The Lotus Claw formula shows its price (10 Deadwood Tribal Beads) and the reputation it needs (Barkskin Burrow, Honored); the Death Lotus shows where it comes from, since it has no node of its own (Demonsage and Marefoil in Mount Hyjal, the Black Market vendor of Riverglades, Undermine satchels and crates). The tab also reminds you that Herbalism bonuses stack up to +25 (best gloves +5, best gloves enchantment +5, Goldthorn Tea +15). A button hides what you already have.
- **Herb tooltips**: hover a herb to see its color for you (orange, yellow, green, gray, or too high) and what it gives. You can turn this off in the settings.
- Opens next to the profession window when you open Herbalism, and closes when you switch to another profession or close it. Once you have moved the window, it always reopens where you left it. You can turn this off in the settings.
- Item and zone names come from the game, so they appear in your client's language. Herb names are in your client's language too. The interface is in English and French.
- **Your herbs on the maps**: every herb you gather is saved where you picked it. Open the world map to see them as icons, with a border in their color for your skill; hover one to see how many times you picked it there and when. The herbs around you also show on the minimap. Herbs are recognised by their game object, so it works in every language, and nothing is saved in dungeons.
- **Rank cap warning**: when your skill reaches the top of its rank (75, 150 or 225), a message tells you which rank to train and where, because the next herbs won't raise your skill.

## Commands

- `/herb` or `/herbo`: show or hide the window
- `/herb herbs` or `/herbo herbes`: open the herbs tab
- `/herb here` or `/herbo ici`: open the herbs of the zone
- `/herb gear` or `/herbo equipement`: open the gear tab
- `/herb tooltip` or `/herbo infobulle`: turn the herb tooltips on or off
- `/herb reset`: move the window back to its default position
- `/herb minimap` or `/herbo minicarte`: show or hide the minimap button
- `/herb map` or `/herbo carte`: show or hide the herbs you gathered on the world map and the minimap
- `/herb clear` or `/herbo effacer`: erase the herbs saved on the maps
- `/herb news`: what's new in the latest version (this window also opens once after each update)
- `/herb help` or `/herbo aide`: list the commands

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Herbalism Assistant has its own page in the game menu: Options > AddOns > Herbalism Assistant. It has a checkbox for the minimap button, one for opening the window automatically, one for the herb tooltips, one each for the herbs on the world map and on the minimap, and one for the rank cap warning.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's Herbalism guide for WoW Forever from 1 to 225 (updated 24 December 2026); from 225 to 300 the zones are the ones with the most herbs on Wowhead's maps (1 December 2026). The skills and colors of every herb up to 300 match the guide's herb table.
- Herb colors follow the guide: orange from the skill a herb needs, yellow at +25, green at +65 and gray at +100. Each herb gives at most one point.
- Herbalism bonuses stack up to +25 (Wowhead guide). Goldthorn Tea (+15) is reported not to work for now.
- What each herb gives comes from the "Herbalism" tab of Wowhead's WoW Forever object pages, and the number of herbs per zone from their maps (1 December 2026).
- No tool is needed to gather herbs.

## License

MIT. Made by Aipickk.

## Names in French

On a French client, the names of vendors, trainers, monsters and quests are shown in French. They come from Wowhead's French WoW Forever pages and from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license).

## Fonts

The window uses IM Fell English SC and Crimson Text, under the SIL Open Font License (license files in Media/Fonts).

---

# Assistant Herboristerie

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit où cueillir pour monter l'Herboristerie de 1 à 300, quelles herbes donnent des points à ta compétence, ce que donne chaque herbe et où elle pousse, les herbes de ta zone, quel équipement aide, et la couleur d'une herbe directement dans son infobulle.

## Fonctions

- Détecte ta compétence d'Herboristerie et affiche l'étape actuelle de la route : où cueillir selon ta faction et combien de points il reste.
- Liste les herbes des zones de l'étape qui donnent des points à ta compétence, avec leur couleur (orange, jaune, vert), les meilleures en premier.
- Affiche ta compétence effective (ta compétence plus le bonus de ton équipement) quand tu as un bonus.
- **Ton équipement d'herboriste** : les gants d'herboriste que tu portes et la prochaine amélioration que tu peux obtenir à ton niveau, avec où la trouver.
- Te rappelle d'apprendre le rang suivant au bon moment, avec les maîtres d'Herboristerie de ta faction.
- **Tauren** : te rappelle que dans Forever, Culture ne donne plus +15 en Herboristerie : elle fait pousser une copie d'une herbe proche, que tu peux cueillir même sans la compétence demandée (3 s d'incantation, 15 min de recharge).
- **Onglet Herbes** : les 32 sortes d'herbes, du Pacifique au Lotus noir et aux nouvelles herbes du mont Hyjal, avec la compétence demandée et quand elles passent au jaune, au vert et au gris, ce qu'elles donnent (herbe, graines, les nouveaux matériaux rares et le Lotus mortifère de la Sauge démoniaque et du Hantefeuille, avec leur chance, et le Lotus noir en bonus à 1-3 % des herbes de haut niveau), où elles poussent (près des arbres, sur les collines, sous l'eau...) et les zones où il y en a le plus. Ta couleur pour chaque herbe est à côté de son nom.
- **Onglet Ici** : les herbes de ta zone (47 zones, donjons compris), avec combien Wowhead en a trouvé sur sa carte et leur couleur pour toi. Une liste déroulante permet de choisir n'importe quelle autre zone.
- **Onglet Équipement** : tous les objets d'herboriste que ta faction peut obtenir (Gants d'apothicaire, Gants d'herboriste, gants de Forever, les trois enchantements de gants, le Lotus mortifère, Thé de dorépine, Récolte sauvage, la Bougie d'encens et les deux plans de camp), avec leur bonus, le niveau ou la compétence demandés, où les trouver (vendeur et zone, monstre avec zone et niveau, quête avec zone et niveau) et si tu les as. La formule Griffe du lotus affiche son prix (10 Perles tribales mort-bois) et la réputation demandée (Terrier des Peau-d'écorce, Honoré) ; le Lotus mortifère affiche d'où il vient, puisqu'il n'a pas de point de récolte à lui (Sauge démoniaque et Hantefeuille au mont Hyjal, le vendeur du marché noir des Rives Claires, sacoches et caisses de Terremine). L'onglet rappelle aussi que les bonus d'Herboristerie se cumulent jusqu'à +25 (meilleurs gants +5, meilleur enchantement de gants +5, Thé de dorépine +15). Un bouton masque ce que tu as déjà.
- **Infobulles des herbes** : passe la souris sur une herbe pour voir sa couleur pour toi (orange, jaune, vert, gris ou trop haut) et ce qu'elle donne. Tu peux le désactiver dans les réglages.
- S'ouvre à côté de la fenêtre de métier quand tu ouvres l'Herboristerie, et se ferme quand tu passes à un autre métier ou que tu la fermes. Une fois que tu as déplacé la fenêtre, elle se rouvre toujours là où tu l'as laissée. Tu peux le désactiver dans les réglages.
- Les noms des objets et des zones viennent du jeu, dans la langue de ton client. Les noms des herbes aussi. L'interface est en français et en anglais.
- **Tes herbes sur les cartes** : chaque herbe que tu récoltes est enregistrée à l'endroit où tu l'as cueillie. Ouvre la carte du monde pour les voir sous forme d'icônes, avec un bord de leur couleur pour ta compétence ; passe la souris sur l'une d'elles pour voir combien de fois tu l'as récoltée là et quand. Les herbes autour de toi s'affichent aussi sur la minicarte. Les herbes sont reconnues par leur objet de jeu, donc ça marche dans toutes les langues, et rien n'est enregistré dans les donjons.
- **Alerte de plafond** : quand ta compétence atteint le maximum de son rang (75, 150 ou 225), un message te dit quel rang apprendre et où, car les herbes suivantes ne la feront plus monter.

## Commandes

- `/herbo` ou `/herb` : afficher ou cacher la fenêtre
- `/herbo herbes` ou `/herb herbs` : ouvrir l'onglet des herbes
- `/herbo ici` ou `/herb here` : ouvrir les herbes de la zone
- `/herbo equipement` ou `/herb gear` : ouvrir l'onglet équipement
- `/herbo infobulle` ou `/herb tooltip` : activer ou désactiver les infobulles des herbes
- `/herbo reset` : replacer la fenêtre à sa position de départ
- `/herbo minicarte` ou `/herb minimap` : afficher ou cacher le bouton de la minicarte
- `/herbo carte` ou `/herb map` : afficher ou cacher les herbes récoltées sur la carte du monde et la minicarte
- `/herbo effacer` ou `/herb clear` : effacer les herbes enregistrées sur les cartes
- `/herbo nouveautes` : les nouveautés de la dernière version (cette fenêtre s'ouvre aussi une fois après chaque mise à jour)
- `/herbo aide` ou `/herb help` : lister les commandes

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Assistant Herboristerie a sa page dans le menu du jeu : Options > AddOns > Assistant Herboristerie. Elle contient une case pour le bouton de la minicarte, une pour l'ouverture automatique, une pour les infobulles des herbes, une pour les herbes sur la carte du monde, une pour celles de la minicarte et une pour l'alerte de plafond.

## Remarques

- La banque n'est comptée qu'après l'avoir ouverte une fois dans la session.
- La route suit le guide de l'Herboristerie de Wowhead pour WoW Forever de 1 à 225 (mis à jour le 24 décembre 2026) ; de 225 à 300, les zones sont celles qui ont le plus d'herbes sur les cartes de Wowhead (1er décembre 2026). La compétence et les couleurs de chaque herbe jusqu'à 300 correspondent au tableau des herbes du guide.
- Les couleurs des herbes suivent le guide : orange dès la compétence demandée, jaune à +25, vert à +65 et gris à +100. Chaque herbe donne au plus un point.
- Les bonus d'Herboristerie se cumulent jusqu'à +25 (guide Wowhead). Le Thé de dorépine (+15) ne marcherait pas pour l'instant d'après les joueurs.
- Ce que donne chaque herbe vient de l'onglet « Herboristerie » des pages d'objets WoW Forever de Wowhead, et le nombre d'herbes par zone de leurs cartes (1er décembre 2026).
- Aucun outil n'est nécessaire pour cueillir.

## Licence

MIT. Fait par Aipickk.

## Noms en français

Sur un client français, les noms des vendeurs, des maîtres, des monstres et des quêtes sont en français. Ils viennent des pages françaises WoW Forever de Wowhead et de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT).

## Polices

La fenêtre utilise IM Fell English SC et Crimson Text, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
