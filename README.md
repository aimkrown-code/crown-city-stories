# Krown City Mada

Prototype de jeu 3D Android sous Godot 4.3, en français, pensé pour un fonctionnement hors ligne et les téléphones Android ARM64.

## Contenu actuel du prototype
- Petit quartier 3D procédural inspiré d'Antananarivo et des Hautes Terres : terre rouge, maisons, avenue, marché et rizières.
- Personnage en troisième personne : déplacement, course et saut.
- Véhicule prototype avec caméra dédiée et conduite.
- Interface tactile, affichage de monnaie fictive et sauvegarde locale.
- Rendu Godot Mobile en mode Compatibility pour viser une meilleure compatibilité avec les appareils de milieu de gamme.

## Commandes
- Clavier : WASD ou flèches pour bouger, Maj pour courir, Espace pour sauter.
- Écran tactile : boutons directionnels, courir et sauter.
- Approcher la voiture puis utiliser « Entrer / Sortir ».

## Compiler l'APK Android
Le dépôt contient `.github/workflows/android-apk.yml`. Le workflow installe Godot 4.3, Java 17 et les composants Android, puis exporte un APK de débogage ARM64. L'APK est publié comme artefact GitHub Actions lorsque le workflow aboutit.

## État et limites
Ce dépôt est un prototype technique, pas encore un jeu complet ni photoréaliste. La carte est une scène procédurale de démonstration, sans données cartographiques Google Maps, sans assets photographiques haute fidélité, sans missions complètes ni contenu final. La compilation automatique et l'installation sur un téléphone doivent encore être validées par un build réussi et un test réel sur appareil.
