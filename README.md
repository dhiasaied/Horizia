# Horizia - Application de Gestion du Temps

![Horizia Logo](assets/images/logo.png)

## 📱 Description

**Horizia** est une application Flutter complète et polyvalente de gestion du temps, intégrant quatre fonctionnalités principales : **alarme**, **horloge**, **chronomètre** et **minuteur**. Conçue avec une interface moderne et intuitive, elle offre une expérience utilisateur exceptionnelle pour organiser efficacement son temps au quotidien.

## ✨ Fonctionnalités Principales

### 🔔 Alarme
- **Programmation multiple** : Créez plusieurs alarmes simultanément
- **Personnalisation avancée** : Choix de sons, vibration, snooze intelligent
- **Récurrence flexible** : Quotidien, jours spécifiques de la semaine
- **Gestion intuitive** : Création, édition et suppression en un geste
- **Notifications intelligentes** : Évite les déclenchements multiples

### 🕐 Horloge
- **Affichage double** : Analogique et numérique
- **Thèmes personnalisables** : Classique, Sombre, Nature, Océan
- **Styles d'aiguilles** : Classique, Moderne, Minimaliste
- **Polices variées** : Inter, Roboto, Open Sans, Lato
- **Mode plein écran** : Expérience immersive
- **Mode veilleuse** : Luminosité réglable

### ⏱️ Chronomètre
- **Précision extrême** : Suivi au centième de seconde
- **Gestion des tours** : Enregistrement et analyse des performances
- **Contrôles complets** : Start, pause, reprise, reset
- **Historique détaillé** : Consultation des sessions précédentes
- **Interface optimisée** : Lisibilité parfaite même en mouvement

### ⏰ Minuteur
- **Multiples compteurs** : Créez plusieurs minuteurs en parallèle
- **Durées personnalisées** : De quelques secondes à plusieurs heures
- **Notifications complètes** : Son, vibration, rappels visuels
- **Gestion avancée** : Start, pause, reprise, arrêt, reset
- **Actions groupées** : Démarrer/arrêter tous les minuteurs

## 🎨 Interface et Design

### Design System
- **Material Design 3** : Interface moderne et cohérente
- **Thèmes adaptatifs** : Clair, sombre et automatique
- **Animations fluides** : Transitions élégantes avec Flutter Animate
- **Responsive** : Optimisé pour smartphones et tablettes
- **Accessibilité** : Support des lecteurs d'écran

### Navigation
- **Navigation intuitive** : 4 onglets principaux facilement accessibles
- **Transitions fluides** : Animations entre les écrans
- **Feedback visuel** : Indicateurs clairs de l'état des fonctionnalités
- **Gestes naturels** : Interactions tactiles intuitives

## 🛠️ Architecture Technique

### Technologies Utilisées
- **Flutter 3.6+** : Framework de développement cross-platform
- **Dart** : Langage de programmation moderne et performant
- **Provider** : Gestion d'état simple et efficace
- **SharedPreferences** : Persistance des données utilisateur
- **SQLite** : Base de données locale pour l'historique

### Structure du Projet
```
lib/
├── models/          # Modèles de données
├── screens/         # Écrans principaux
├── widgets/         # Composants réutilisables
├── services/        # Services métier
├── providers/       # Gestion d'état
└── main.dart        # Point d'entrée
```

### Modèles de Données
- **Alarm** : Gestion complète des alarmes avec récurrence
- **TimerModel** : Minuteurs avec options de personnalisation
- **StopwatchModel** : Chronomètre avec historique des tours
- **Lap** : Enregistrement des tours du chronomètre

## 🚀 Installation et Configuration

### Prérequis
- Flutter SDK 3.6.1 ou supérieur
- Dart SDK 3.6.1 ou supérieur
- Android Studio / Xcode pour le développement mobile
- VS Code avec extensions Flutter recommandées

### Installation
1. **Cloner le projet**
   ```bash
   git clone https://github.com/votre-username/horizia.git
   cd horizia
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Lancer l'application**
   ```bash
   flutter run
   ```

### Configuration des Permissions

#### Android
- **Notifications** : Pour les alarmes et minuteurs
- **Vibration** : Pour les alertes haptiques
- **Audio** : Pour les sons d'alarme

#### iOS
- **Notifications** : Demande d'autorisation au premier lancement
- **Audio** : Accès aux sons système

## 📱 Compatibilité

### Plateformes Supportées
- ✅ **Android** : API 21+ (Android 5.0+)
- ✅ **iOS** : iOS 12.0+
- ✅ **Web** : Navigateurs modernes
- ✅ **Desktop** : Windows, macOS, Linux

### Résolutions d'Écran
- **Smartphones** : 320dp - 480dp
- **Tablettes** : 600dp - 840dp
- **Desktop** : 840dp+

## 🔧 Personnalisation

### Thèmes
- **Couleurs** : Palette personnalisable via ColorScheme
- **Polices** : Intégration de Google Fonts
- **Animations** : Durées et courbes ajustables
- **Icônes** : Support des Material Icons

### Sons et Vibrations
- **Sons d'alarme** : Formats MP3, WAV, OGG
- **Vibrations** : Patterns personnalisables
- **Notifications** : Styles adaptatifs par plateforme

## 📊 Performance

### Optimisations
- **Lazy Loading** : Chargement à la demande des composants
- **Mémoire** : Gestion efficace des ressources
- **Batterie** : Minimisation de la consommation
- **Rendu** : 60 FPS garantis sur tous les appareils

### Métriques
- **Taille APK** : < 50 MB
- **Démarrage** : < 3 secondes
- **Mémoire** : < 100 MB en utilisation normale
- **Batterie** : Impact minimal en arrière-plan

## 🧪 Tests

### Tests Automatisés
- **Tests unitaires** : Couverture > 80%
- **Tests de widgets** : Validation de l'interface
- **Tests d'intégration** : Flux utilisateur complets
- **Tests de performance** : Métriques de performance

### Exécution des Tests
```bash
# Tests unitaires
flutter test

# Tests avec couverture
flutter test --coverage

# Tests d'intégration
flutter drive --target=test_driver/app.dart
```

## 📈 Roadmap

### Version 1.1
- [ ] Synchronisation cloud
- [ ] Widgets d'accueil
- [ ] Statistiques avancées
- [ ] Export des données

### Version 1.2
- [ ] Mode veilleuse intelligent
- [ ] Intégration calendrier
- [ ] Rappels personnalisés
- [ ] Support des wearables

### Version 2.0
- [ ] Intelligence artificielle
- [ ] Analyse des habitudes
- [ ] Recommandations personnalisées
- [ ] Intégration IoT

## 🤝 Contribution

### Comment Contribuer
1. **Fork** le projet
2. **Créez** une branche pour votre fonctionnalité
3. **Commitez** vos changements
4. **Poussez** vers la branche
5. **Ouvrez** une Pull Request

### Standards de Code
- **Dart** : Respect des conventions officielles
- **Flutter** : Guidelines Material Design
- **Tests** : Tests pour toutes les nouvelles fonctionnalités
- **Documentation** : Commentaires et documentation API

## 📄 Licence

Ce projet est sous licence **MIT**. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 🙏 Remerciements

- **Flutter Team** : Pour l'excellent framework
- **Material Design** : Pour les guidelines de design
- **Communauté Flutter** : Pour le support et les contributions
- **Utilisateurs** : Pour les retours et suggestions

## 📞 Support

### Contact
- **Email** : support@horizia.app
- **GitHub** : [Issues](https://github.com/votre-username/horizia/issues)
- **Discord** : [Serveur communautaire](https://discord.gg/horizia)

### Documentation
- **Wiki** : [Documentation complète](https://github.com/votre-username/horizia/wiki)
- **API Reference** : [Documentation API](https://horizia.app/docs)
- **Tutoriels** : [Guides d'utilisation](https://horizia.app/tutorials)

---

**Horizia** - Organisez votre temps, maximisez votre productivité ! ⏰✨
