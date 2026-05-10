# A Game of War

<p align="center"><a href="#english">English</a> · <a href="#français">Français</a> · <a href="#türkçe">Türkçe</a></p>

---

## English

# A Game of War — Godot P2P Edition

A digital, peer-to-peer multiplayer adaptation of Guy Debord's 1978 tabletop board game,  
**"A Game of War"** *(Le Jeu de la Guerre)*, built with **Godot Engine 4** and **WebRTC**.

---

### Download

> Requires an active internet connection for P2P matchmaking, or you can use the "Solo Test" mode to test mechanics locally against a randomized enemy deployment.

| Platform | File | Notes |
|----------|------|-------|
| 🐧 Linux (Debian/Ubuntu) | `A_Game_of_War_amd64.deb` | Install via `sudo apt install ./A_Game_of_War_amd64.deb` |
| 🐧 Linux (x86_64) | `A_Game_of_War_linux.zip` | Extract, run `.x86_64` |
| 🪟 Windows (x86_64) | `A_Game_of_War_windows.zip` | Extract, run `.exe` |
| 🤖 Android | `A_Game_of_War.apk` | Enable "Install from unknown sources" |

**Linux / Windows:** Both archives contain two files — the executable and the WebRTC native library (`.so` / `.dll`). Keep them in the same folder. Do not move the executable without its library.

**Android:** Single `.apk` file. Install directly.

---

### How to Play

1. **Host (South):** Opens the app, clicks **"Host Game"**, and shares the 4-letter room code with the opponent.
2. **Client (North):** Opens the app, enters the code, clicks **"Join Game"**.
3. Both players are connected via WebRTC P2P. Deploy your units on your half of the board.
4. Click **"Finish Placement"** when your army is set. The battle begins when both are ready.

---

### Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 1.png" width="480"/><br/><sub>Lobby — awaiting connection</sub></td>
    <td align="center"><img src="screenshots/Screenshot 2.png" width="480"/><br/><sub>Room created, waiting for opponent</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 3.png" width="480"/><br/><sub>Deployment phase — placing units</sub></td>
    <td align="center"><img src="screenshots/Screenshot 4.png" width="480"/><br/><sub>Full army deployed — communication lines visible</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/Screenshot 5.png" width="960"/><br/>
  <sub>Battle underway — both armies on the board, North (copper) vs South (brass)</sub>
</p>

### Overview

Guy Debord, the French Marxist theorist and founder of the Situationist International, designed this game in 1965 (published 1977) to model the strategic logic of 18th-century Napoleonic warfare. Dice are absent by design: combat is resolved through pure power calculation, severed communication lines, and absolute strategic positioning.

This project reconstructs Debord's original fixed map within a **Brutalist / Industrial 3D aesthetic** and connects two players across the internet via **WebRTC P2P** — no dedicated game server required.

---

### Features

- **Deterministic Combat:** No RNG. Every engagement is resolved by summing the offensive and defensive strength of all units in range.
- **Communication Lines (BFS):** Units must maintain an unbroken line back to their Arsenal to act. Mountains block signals; Relay units propagate them.
- **WebRTC P2P Multiplayer:** Direct peer-to-peer connection brokered by a lightweight Node.js signaling server. Once connected, all game data flows directly between players.
- **Solo Test Mode:** Deploys a randomized enemy army, allowing you to test mechanics and play against yourself without a network connection.
- **Simultaneous Blind Deployment:** Both players deploy their armies independently. Neither side sees the other's formation until the battle begins.
- **Cross-Platform:** Linux, Windows, and Android. A Linux host can play against an Android client without modification.

---

### Building from Source

This is a standard Godot 4 project with a GDExtension dependency (WebRTC).

1. Install [Godot Engine 4.x](https://godotengine.org/).
2. Clone the repository.
3. Import `a-game-of-war/project.godot`.
4. Click **Play** — the Lobby scene will open.

The WebRTC native libraries are included under `webrtc/lib/`. No separate installation is required.

---

### Credits & Attribution

- **Rules & Game Design:** Alice Becker-Ho and Guy Debord, *A Game of War*, trans. Donald Nicholson-Smith, Atlas Press, 2007.
- **Development:** Coded autonomously by **Gemini** and **Claude** within the **Antigravity** agentic IDE environment, via collaborative pair-programming with the author.

---

### License

**GNU General Public License v3.0 (GPLv3)**. See `LICENSE` for full terms.  
You are free to study, fork, and redistribute this project. Any derivative work must remain open-source under the same terms.

---
---

## Français

# Le Jeu de la Guerre — Édition Godot P2P

Une adaptation vidéoludique, en peer-to-peer, du jeu de plateau **« Le Jeu de la Guerre »** par Guy Debord, édité en 1978. Codé avec **Godot Engine 4** et **WebRTC**.

---

### Téléchargement

> Nécessite une connexion internet active pour le matchmaking P2P, ou vous pouvez utiliser le mode "Solo Test" pour tester les mécaniques localement contre un déploiement ennemi aléatoire.

| Plateforme | Fichier | Notes |
|------------|---------|-------|
| 🐧 Linux (Debian/Ubuntu) | `A_Game_of_War_amd64.deb` | Installer via `sudo apt install ./A_Game_of_War_amd64.deb` |
| 🐧 Linux (x86_64) | `A_Game_of_War_linux.zip` | Extraire, lancer `.x86_64` |
| 🪟 Windows (x86_64) | `A_Game_of_War_windows.zip` | Extraire, lancer `.exe` |
| 🤖 Android | `A_Game_of_War.apk` | Activer « Sources inconnues » |

**Linux / Windows :** Chaque dossier contient deux documents — le fichier principal et le dossier WebRTC native library (`.so` / `.dll`). Ils sont à garder dans le même dossier. Ne pas déplacer l'application sans les documents.

**Android :** Un seul fichier `.apk` à installer directement.

---

### Comment jouer

1. **L'hôte (Sud) :** Ouvre l'application, clique sur **« Host Game »**, et transmet le code du serveur à 4 chiffres à son adversaire.
2. **Le client (Nord) :** Ouvre l'application, entre le code, et clique sur **« Join Game »**.
3. Les joueurs sont connectés via WebRTC P2P. Déployez vos unités sur votre partie du terrain.
4. Cliquez sur **« DÉPLOIEMENT TERMINÉ »** lorsque votre armée est prête. La partie commence quand les deux adversaires sont prêts.

---

### Captures d'écrans

<table>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 1.png" width="480"/><br/><sub>Écran titre — en attente de connexion</sub></td>
    <td align="center"><img src="screenshots/Screenshot 2.png" width="480"/><br/><sub>Serveur créé, en attente de votre adversaire</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 3.png" width="480"/><br/><sub>Phase de déploiement — placement des unités</sub></td>
    <td align="center"><img src="screenshots/Screenshot 4.png" width="480"/><br/><sub>Armée déployée — lignes de communication visibles</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/Screenshot 5.png" width="960"/><br/>
  <sub>Bataille en cours — les deux armées sont visibles sur le terrain, Nord (Cuivre) contre Sud (Laiton)</sub>
</p>

### Description

Guy Debord, théoricien marxiste français, et membre fondateur des situationnistes, a créé ce jeu de plateau en 1965 (publié en 1977), utilisant les théories de Clausewitz sur la base des guerres classiques du dix-huitième siècle, prolongé par les guerres de la révolution et de l'empire. Les dés sont absents à dessein : les parties se gagnent par le calcul, la coupure des lignes de communication ennemies, et le positionnement stratégique.

Ce projet reconstruit le plateau originellement pensé par Debord dans une **esthétique brutaliste/industrielle 3D** et met en lien les joueurs par le biais de **WebRTC P2P** — aucun serveur dédié n'est nécessaire.

---

### Caractéristiques

- **Combat déterministe :** Aucun RNG. Chaque tour se joue en utilisant la totalité des forces défensives et offensives des unités présentes.
- **Lignes de transmissions :** Les unités doivent maintenir une ligne de transmission ininterrompue avec leur arsenal pour agir. Les cases-montagnes bloquent le signal ; les unités de transmissions les propagent.
- **WebRTC P2P multijoueurs :** Connexion directe en peer-to-peer maintenue par un serveur de signalisation en Node.js léger. Une fois connectées, les données de chaque partie sont échangées directement entre les joueurs.
- **Mode Solo Test :** Déploie une armée ennemie aléatoire, vous permettant de tester les mécaniques et de jouer seul sans connexion réseau.
- **Déploiement simultané à l'aveugle :** Chaque joueur déploie ses unités indépendamment. Les joueurs ne découvrent les déploiements adverses qu'au début de la partie.
- **Multiplateforme :** Linux, Windows et Android. Un utilisateur Linux peut jouer contre un utilisateur Android sans modification nécessaire.

---

### Coder depuis la source

Ceci est un projet Godot 4 standard utilisant une extension GDExtension dépendante (WebRTC).

1. Installez [Godot Engine 4.x](https://godotengine.org/).
2. Dupliquez le répertoire.
3. Importez `a-game-of-war/project.godot`.
4. Cliquez **Play** — la page d'accueil s'ouvre.

Les librairies WebRTC natives sont incluses dans `webrtc/lib/`. Aucune autre installation n'est requise.

---

### Sources et citations

- **Règles & Game Design :** Alice Becker-Ho et Guy Debord, *A Game of War*, trad. Donald Nicholson-Smith, Atlas Press, 2007. — *Le Jeu de la Guerre*, édition corrigée et augmentée de documents retrouvés, Gallimard, Paris, 2006.
- **Développement :** Codé de manière autonome par **Gemini** et **Claude** au sein de l'environnement IDE agentique **Antigravity**, via une programmation collaborative en binôme avec l'auteur.

---

### Licence

**Licence publique générale GNU v3.0 (GPLv3)**. Voir le fichier `LICENSE` pour les conditions complètes.  
Vous êtes libre d'étudier, de dupliquer et de redistribuer ce projet. Toute œuvre dérivée doit rester libre et sous une licence similaire.

---
---

## Türkçe

# A Game of War — Godot P2P Sürümü

Guy Debord'un 1978 tarihli masa oyunu **"A Game of War"** *(Le Jeu de la Guerre)* 'in **Godot Engine 4** ve **WebRTC** ile geliştirilmiş dijital, eşler arası (P2P) çok oyunculu adaptasyonu.

---

### İndirme

> P2P Eşleşme için aktif internet bağlantısı gerektirir, veya ağ bağlantısı olmadan mekanikleri test etmek için "Solo Test" modunu kullanabilirsiniz.

| Platform | Dosya | Notlar |
|----------|-------|--------|
| 🐧 Linux (Debian/Ubuntu) | `A_Game_of_War_amd64.deb` | `sudo apt install ./A_Game_of_War_amd64.deb` ile kurun |
| 🐧 Linux (x86_64) | `A_Game_of_War_linux.zip` | Çıkart, `.x86_64` dosyasını çalıştır |
| 🪟 Windows (x86_64) | `A_Game_of_War_windows.zip` | Çıkart, `.exe` dosyasını çalıştır |
| 🤖 Android | `A_Game_of_War.apk` | "Bilinmeyen kaynaklardan yükleme"yi etkinleştir |

**Linux / Windows:** Her iki arşiv de iki dosya içerir — çalıştırılabilir dosya ve WebRTC yerel kütüphanesi (`.so` / `.dll`). Bunları aynı klasörde tutun. Çalıştırılabilir dosyayı kütüphanesi olmadan taşımayın.

**Android:** Tek `.apk` dosyası. Doğrudan yükleyin.

---

### Nasıl Oynanır

1. **Kurucu (Güney):** Uygulamayı açar, **"Oda Kur"** butonuna tıklar ve 4 harfli oda kodunu rakibe iletir.
2. **Katılımcı (Kuzey):** Uygulamayı açar, kodu girer, **"Katıl"** butonuna tıklar.
3. Her iki oyuncu WebRTC P2P ile bağlanır. Birimlerinizi kendi yarı sahanıza yerleştirin.
4. Ordunuz hazır olduğunda **"Yerleşimi Bitir"** butonuna tıklayın. Her iki taraf da hazır olduğunda savaş başlar.

---

### Ekran Görüntüleri

<table>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 1.png" width="480"/><br/><sub>Lobi — bağlantı bekleniyor</sub></td>
    <td align="center"><img src="screenshots/Screenshot 2.png" width="480"/><br/><sub>Oda kuruldu, rakip bekleniyor</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/Screenshot 3.png" width="480"/><br/><sub>Dizilim aşaması — birimler yerleştiriliyor</sub></td>
    <td align="center"><img src="screenshots/Screenshot 4.png" width="480"/><br/><sub>Tüm ordu konuşlandırıldı — iletişim hatları görünür</sub></td>
  </tr>
</table>

<p align="center">
  <img src="screenshots/Screenshot 5.png" width="960"/><br/>
  <sub>Savaş devam ediyor — her iki ordu da tahtada, Kuzey (bakır) vs Güney (pirinç)</sub>
</p>

### Genel Bakış

Fransız Marksist teorisyen ve Sitüasyonist Enternasyonal'in kurucusu Guy Debord, bu oyunu 1965'te (1977'de yayımlandı) 18. yüzyıl Napolyon savaş stratejisinin mantığını modellemek için tasarladı. Zar kasıtlı olarak yoktur: muharebe, saf güç hesaplaması, kesilen iletişim hatları ve mutlak stratejik konumlanma üzerinden çözümlenir.

Bu proje, Debord'un orijinal sabit haritasını **Brütalist / Endüstriyel 3D estetiği** içinde yeniden inşa eder ve iki oyuncuyu internet üzerinden **WebRTC P2P** ile birbirine bağlar — özel oyun sunucusu gerekmez.

---

### Özellikler

- **Deterministik Savaş:** RNG yok. Her çatışma, menzildeki tüm birimlerin saldırı ve savunma güçlerinin toplamıyla çözümlenir.
- **İletişim Hatları (BFS):** Birimler, harekete geçebilmek için cephaneliklerine kesintisiz bir hat sürdürmelidir. Dağlar sinyali keser; Röle birimleri sinyali iletir.
- **WebRTC P2P Çok Oyunculu:** Hafif bir Node.js sinyal sunucusu aracılığıyla kurulan doğrudan eşler arası bağlantı. Bağlantı sağlandıktan sonra tüm oyun verileri doğrudan oyuncular arasında akar.
- **Solo Test Modu:** Rastgele bir düşman ordusu konuşlandırarak, ağ bağlantısı olmadan mekanikleri test etmenize ve kendi kendinize oynamanıza olanak tanır.
- **Eşzamanlı Gizli Dizilim:** Her iki oyuncu da ordularını bağımsız olarak konuşlandırır. Savaş başlayana kadar hiçbir taraf diğerinin düzenini göremez.
- **Çapraz Platform:** Linux, Windows ve Android. Bir Linux ana bilgisayar, herhangi bir değişiklik yapmadan bir Android istemciye karşı oynayabilir.

---

### Kaynak Koddan Derleme

Bu, GDExtension bağımlılığı (WebRTC) olan standart bir Godot 4 projesidir.

1. [Godot Engine 4.x](https://godotengine.org/) kurun.
2. Depoyu klonlayın.
3. `a-game-of-war/project.godot` dosyasını içe aktarın.
4. **Play** butonuna tıklayın — Lobi sahnesi açılacaktır.

WebRTC yerel kütüphaneleri `webrtc/lib/` altında dahildir. Ayrı bir kurulum gerekmez.

---

### Kaynak ve Atıf

- **Kurallar ve Oyun Tasarımı:** Alice Becker-Ho ve Guy Debord, *A Game of War*, çev. Donald Nicholson-Smith, Atlas Press, 2007.
- **Geliştirme:** **Antigravity** ajantik IDE ortamında, yazarla işbirlikçi eşli programlama yoluyla **Gemini** ve **Claude** tarafından otonom olarak kodlanmıştır.

---

### Lisans

**GNU Genel Kamu Lisansı v3.0 (GPLv3)**. Tam koşullar için `LICENSE` dosyasına bakın.  
Bu projeyi incelemekte, çatallamakta ve yeniden dağıtmakta özgürsünüz. Türetilmiş her çalışma aynı koşullar altında açık kaynak kalmalıdır.
