# 🚂 Harpy Express — correctifs `mcmurder-tweaks`

Mod **non officiel** pour le modpack *The Last Voyage of the Harpy Express* **1.4.1**. Il s'installe **à côté** du
mod Wathe officiel (sans le remplacer) et ne contient aucun code de Wathe.

**Installation (Windows, Modrinth App ou Lunar Client), Minecraft fermé :** téléchargez
[patch-daro-murder.cmd](https://github.com/noeklk/patched-murder/releases/latest/download/patch-daro-murder.cmd) et double-cliquez dessus.
Relancez-le à chaque nouveau correctif. Désinstaller :
[uninstall.cmd](https://github.com/noeklk/patched-murder/releases/latest/download/uninstall.cmd).

## 📋 Correctifs

| N° | Correctif | Ce qui change | Côté | Depuis | État |
|----|-----------|---------------|------|--------|------|
| 1 | 🛒 Boutique en grille | La boutique du tueur s'affiche en grille (6 × 2) au lieu d'une ligne qui sort de l'écran | Joueur | 1.0.0 | ✅ Actif |
| 2 | 👥 Partie à 5 joueurs | Les modes *Murder* et *Secret Murder* démarrent à 5 joueurs au lieu de 6 | Serveur (+ compteur du lobby chez le joueur) | 1.0.0 | ✅ Actif |

**Côté** : *Joueur* = il faut installer le mod pour en profiter. *Serveur* = appliqué par le serveur ; chez vous, le
mod ne change que l'affichage.

### Technique
- **1** — `ShopGridMixin` (client) : range les `StoreItemWidget` de Wathe en grille centrée à la fin de
  `LimitedInventoryScreen#init`. L'ordre des articles et les achats ne changent pas.
- **2** — `GameFunctionsMinPlayersMixin` (serveur, `GameFunctions.startGame`) et
  `LobbyPlayersRendererMinPlayersMixin` (client, compteur du lobby). Réglable avec `-Dmcmurder.minPlayers=N`.

Les injections sont non bloquantes (`defaultRequire: 0`) : sur une autre version de Wathe, le mod ne fait rien.

## Historique

| Version | Date | Changements |
|---------|------|-------------|
| 1.0.0 | 2026-12-11 | Première version : correctifs 1 et 2. |

---

Build : `./gradlew build` (JDK 21) → `build/libs/`. Licence : MIT. Wathe est © doctor4t (tous droits réservés) et
n'est **ni inclus ni redistribué** ici.
