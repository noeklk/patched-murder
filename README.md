# 🚂 Harpy Express — correctif `mcmurder-tweaks`

Petit mod **non officiel** à ajouter au modpack *The Last Voyage of the Harpy Express* **1.4.1** :

- 🛒 **La boutique du tueur s'affiche en grille** (6 × 2) au lieu d'une longue ligne qui sort de l'écran.
- 👥 **Une partie peut démarrer à 5 joueurs** (au lieu de 6). Ce réglage est appliqué par le serveur ; chez vous, il
  change seulement le compteur du lobby.

Il s'ajoute **à côté** du mod Wathe officiel, sans le remplacer, et ne contient aucun code de Wathe.

📋 **Liste complète des correctifs, historique et futurs correctifs : [PATCHES.md](PATCHES.md).**

## ⚡ Installation en une commande

Avant de commencer : le modpack **Harpy Express 1.4.1** doit être installé dans le **Modrinth App** ou dans un
profil **Lunar Client** (mod Wathe compris), et **Minecraft doit être fermé**. L'installateur est pour **Windows**
uniquement.

### Windows — le plus simple : double-clic
1. Téléchargez **[install.cmd](https://github.com/noeklk/patched-murder/releases/latest/download/install.cmd)**.
2. **Double-cliquez** dessus. Une fenêtre s'ouvre, installe le correctif, puis attend que vous appuyiez sur une touche.
   - Si **« Windows a protégé votre ordinateur »** s'affiche, cliquez sur **Informations complémentaires**, puis sur
     **Exécuter quand même**. Le fichier ne fait que lancer la commande PowerShell ci-dessous : vous pouvez l'ouvrir
     avec le Bloc-notes pour vérifier.
   - Si votre navigateur prévient que le fichier « peut être dangereux », choisissez **Conserver**.

Pour désinstaller : **[uninstall.cmd](https://github.com/noeklk/patched-murder/releases/latest/download/uninstall.cmd)**.

### Windows — en ligne de commande
1. Appuyez sur **Windows + R**, tapez **`powershell`**, puis **Entrée**.
2. Copiez-collez cette ligne, puis **Entrée** :
```powershell
irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
```

Le script trouve tout seul votre profil Harpy Express (Modrinth App ou Lunar Client), télécharge le correctif,
vérifie le fichier et le met dans le dossier `mods`. Relancez ensuite le jeu (**Play** dans le Modrinth App,
**Launch** dans Lunar Client). Pour **mettre à jour** le correctif, relancez simplement la même commande.

## ❌ Désinstaller
Double-cliquez sur **uninstall.cmd** (lien plus haut), ou dans PowerShell :
```powershell
$env:MCMURDER_UNINSTALL=1; irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
```

## 🖐️ Installation à la main (si vous préférez)
1. Téléchargez **`mcmurder-tweaks.jar`** depuis la page
   [Releases](https://github.com/noeklk/patched-murder/releases/latest).
2. Modrinth App → **Library** → clic droit sur *The Last Voyage of the Harpy Express* → **Open folder** → dossier
   **`mods`**.
   Lunar Client : onglet **Mods** du profil → bouton 📁 en haut.
3. Mettez-y `mcmurder-tweaks.jar`. Gardez le fichier `wathe-1.4.1-1.21.1.jar` : il ne faut **pas** le supprimer.

## ❓ Problèmes
- **« Aucun profil Harpy Express trouvé »** : installez d'abord le modpack dans le Modrinth App, ou ajoutez le mod
  Wathe à votre profil Lunar Client. Si votre dossier `mods` est ailleurs (autre launcher, dossier personnalisé),
  indiquez-le à la main dans PowerShell :
  ```powershell
  $env:MCMURDER_MODS_DIR='C:\chemin\vers\mods'; irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex
  ```
- **Lunar Client : le correctif n'apparaît pas** : ouvrez l'onglet **Mods** du profil et vérifiez que
  `mcmurder-tweaks` est **Enabled**.
- **« le mod Wathe officiel manque »** : dans le Modrinth App, faites un clic droit sur le profil, puis **Repair**.
- **Windows bloque le script** : la commande `irm … | iex` ne change aucun réglage. Si votre antivirus la bloque,
  utilisez l'installation à la main.

---

### For developers
Fabric mod for Minecraft 1.21.1, built against Wathe `1.4.1-1.21.1` from Modrinth Maven (`modCompileOnly`, not
bundled). It uses three mixins:

- **`ShopGridMixin`** (client): moves Wathe's own `StoreItemWidget`s into a centred grid at the end of
  `LimitedInventoryScreen#init`. Item order and purchase indexes are unchanged.
- **`GameFunctionsMinPlayersMixin`** (server): rewrites the `minPlayerCount` reads in `GameFunctions.startGame`.
- **`LobbyPlayersRendererMinPlayersMixin`** (client): the same for the lobby counter.

The 6 → 5 change only applies to the murder modes. Set the minimum with `-Dmcmurder.minPlayers=N`. Injections are
non-fatal (`defaultRequire: 0`), so on another Wathe version the mod simply does nothing.

Build with `./gradlew build` (JDK 21). The jar lands in `build/libs/`. Licence: MIT. Wathe is © doctor4t (All
Rights Reserved) and is **not** included or redistributed here.
