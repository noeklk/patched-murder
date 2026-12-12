# 📋 Liste des correctifs — Harpy Express

Tous les correctifs du serveur sont réunis dans **un seul mod**, `mcmurder-tweaks.jar`, installé **à côté** du mod
Wathe officiel (sans le remplacer). Il y a **un seul installateur** (`install.cmd` / `install.ps1`, Windows,
Modrinth App ou Lunar Client) : il installe toujours la **dernière version**, avec tous les correctifs.

👉 **Nouveau correctif annoncé ? Relancez simplement `install.cmd`.** Rien d'autre à faire.

## Correctifs actuels

| N° | Correctif | Ce qui change | Côté | Depuis | État |
|----|-----------|---------------|------|--------|------|
| 1 | 🛒 Boutique en grille | La boutique du tueur s'affiche en grille (6 × 2) au lieu d'une ligne qui sort de l'écran | Joueur | 1.0.0 | ✅ Actif |
| 2 | 👥 Partie à 5 joueurs | Une partie peut démarrer à 5 joueurs au lieu de 6 | Serveur (+ compteur du lobby chez le joueur) | 1.0.0 | ✅ Actif |

**Côté** : *Joueur* = il faut installer le correctif pour en profiter. *Serveur* = déjà appliqué par le serveur ; chez
vous, il ne change que l'affichage.

---

### 1. 🛒 Boutique en grille
- **Problème** : Wathe affiche les 12 articles de la boutique du tueur sur une seule ligne (~450 px). Sur une petite
  fenêtre ou avec une grande échelle d'interface, la ligne sort de l'écran.
- **Correctif** : les boutons de la boutique sont rangés en grille centrée (6 colonnes, ou moins si l'écran est
  étroit) au-dessus de la barre d'inventaire. L'ordre des articles et les achats ne changent pas : seule la position
  bouge.
- **Technique** : `ShopGridMixin` (client), à la fin de `LimitedInventoryScreen#init`.

### 2. 👥 Partie à 5 joueurs
- **Problème** : les modes *Murder* et *Secret Murder* exigent 6 joueurs à bord pour démarrer.
- **Correctif** : le minimum passe à 5. Les autres modes ne sont pas touchés. Réglable côté serveur avec
  `-Dmcmurder.minPlayers=N` (entre 1 et 6).
- **Technique** : `GameFunctionsMinPlayersMixin` (serveur, test de démarrage dans `GameFunctions.startGame`) et
  `LobbyPlayersRendererMinPlayersMixin` (client, compteur du lobby).

---

## Historique des versions

| Version | Date | Changements |
|---------|------|-------------|
| Installateur | 2026-12-12 | L'installateur trouve aussi les profils **Lunar Client** ; option `MCMURDER_MODS_DIR` pour un dossier `mods` personnalisé. Installateur macOS / Linux retiré : Windows uniquement. Le mod ne change pas. |
| 1.0.0 | 2026-12-11 | Première version : correctifs 1 et 2. |

---

## Ajouter un futur correctif (développeurs)

Chaque nouveau correctif va **dans ce même mod** : les joueurs n'ont jamais qu'un fichier et une commande.

1. **Code** : ajoutez un mixin dans `src/main/java/fr/mcmurder/tweaks/mixin/` et déclarez-le dans
   `src/main/resources/mcmurder_tweaks.mixins.json` (`client` = joueur, `mixins` = serveur et joueur).
   - Gardez `defaultRequire: 0` : si une future version de Wathe change, le correctif ne fait rien au lieu de faire
     planter le jeu.
   - **Aucun code de Wathe** ne doit être copié dans ce dépôt (Wathe © doctor4t, tous droits réservés).
   - Un réglage optionnel passe par une propriété système `-Dmcmurder.<nom>=…`, avec le comportement corrigé par
     défaut.
2. **Version** : augmentez `mod_version` dans `gradle.properties` (nouveau correctif = `1.x.0`, simple réparation =
   `1.0.x`). Si besoin, complétez la `description` de `fabric.mod.json`.
3. **Build** : `./gradlew build` (JDK 21) → `build/libs/mcmurder-tweaks-<version>.jar`.
4. **Test** : jeu en local avec le modpack 1.4.1 + le nouveau jar ; vérifiez que les anciens correctifs marchent
   toujours.
5. **Release GitHub** (tag `v<version>`). Les noms des fichiers joints doivent être **exactement** ceux-ci, car
   l'installateur télécharge `releases/latest/download/<nom>` :
   - `mcmurder-tweaks.jar` (le jar renommé, sans numéro de version) ;
   - `mcmurder-tweaks.jar.sha256` (`sha256sum mcmurder-tweaks.jar > mcmurder-tweaks.jar.sha256`). L'installateur
     refuse le fichier si l'empreinte ne correspond pas ;
   - `install.cmd` et `uninstall.cmd` (inchangés, pour garder les liens de téléchargement valides).
6. **Ce fichier** : ajoutez une ligne au tableau *Correctifs actuels*, une section avec le modèle ci-dessous, et une
   ligne à l'*Historique des versions*.
7. **Annonce** : prévenez les joueurs sur Discord : « nouveau correctif, relancez `install.cmd` ».

Pour **retirer** un correctif : supprimez son mixin, passez son état à `❌ Retiré (version x.y.z)` dans le tableau
(ne supprimez pas la ligne), puis suivez les étapes 2 à 7.

### Modèle de section

```markdown
### N. <emoji> <Nom court>
- **Problème** : ce qui ne va pas dans le jeu officiel, vu par un joueur.
- **Correctif** : ce qui change pour le joueur. Ce qui ne change PAS (achats, équilibre…).
- **Technique** : `NomDuMixin` (client / serveur), méthode ciblée dans Wathe. Réglage éventuel `-Dmcmurder.<nom>=…`.
```
