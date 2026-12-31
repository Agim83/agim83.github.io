# MesHeures BTP

App iPhone (SwiftUI, SwiftData, Swift 6, iOS 17+) pour suivre ses heures de travail, ses paniers
repas et ses zones de déplacement. Tout reste sur le téléphone : ni compte, ni réseau.

## Lancer l'app

Il faut un Mac avec **Xcode 16 ou plus récent** (gratuit sur l'App Store).

1. Récupérer le projet :
   `git clone -b claude/jolly-heisenberg-zezaxg https://github.com/Agim83/agim83.github.io.git`
2. Ouvrir `MesHeuresBTP/MesHeuresBTP.xcodeproj`.
3. Choisir un simulateur iPhone en haut de la fenêtre, puis **⌘R**.

### L'installer sur son iPhone

1. Xcode > Settings > Accounts : ajouter son identifiant Apple (un compte gratuit suffit).
2. Cliquer sur le projet **MesHeuresBTP** (colonne de gauche) > cible **MesHeuresBTP** >
   **Signing & Capabilities** > choisir son nom dans **Team**. Si Xcode refuse l'identifiant de
   l'app, changer le « Bundle Identifier ».
3. Brancher l'iPhone et accepter « Faire confiance à cet ordinateur ».
4. Sur l'iPhone : Réglages > Confidentialité et sécurité > **Mode développeur** > activer
   (l'iPhone redémarre). Ce menu n'apparaît qu'après avoir branché le téléphone à Xcode.
5. Sélectionner l'iPhone en haut de Xcode, puis **⌘R**.
6. Au premier lancement : Réglages > Général > VPN et gestion de l'appareil > faire confiance à son
   identifiant Apple.

Avec un compte Apple gratuit, l'app s'arrête au bout de **7 jours** : il suffit de refaire ⌘R, les
données sont conservées. **Supprimer l'app de l'iPhone efface les données.** Le programme payant
Apple Developer (99 $ par an) porte la durée à un an et permet TestFlight.

## Arborescence

```
MesHeuresBTP/
├── MesHeuresBTP.xcodeproj
├── MesHeuresBTP/
│   ├── App/
│   │   ├── MesHeuresBTPApp.swift        point d'entrée, base SwiftData
│   │   └── RootTabView.swift            les 3 onglets
│   ├── Models/
│   │   ├── WorkEntry.swift              journée enregistrée (SwiftData)
│   │   ├── WorkDay.swift                copie « valeur » : brouillon, calculs, export
│   │   ├── TravelZone.swift             zones 0 à 5
│   │   ├── PaySettings.swift            tarifs et réglages
│   │   └── AppSettings.swift            enregistrement des réglages
│   ├── Services/
│   │   ├── WorkEntryStore.swift         lecture et écriture des journées
│   │   ├── PayCalculator.swift          heures sup. et estimation
│   │   ├── MonthReport.swift            récapitulatif du mois : texte et CSV
│   │   └── MonthCSVFile.swift           fichier CSV à partager
│   ├── Utilities/
│   │   ├── AppCalendar.swift            semaines, mois, dates sans fuseau
│   │   └── Format.swift                 38h30, 11,50 €, Lun 12…
│   ├── ViewModels/
│   │   ├── WeekViewModel.swift
│   │   ├── DayEditorViewModel.swift
│   │   └── MonthViewModel.swift
│   ├── Views/
│   │   ├── Week/                        semaine, résumé, ligne d'un jour, saisie
│   │   ├── Month/                       tableau de bord et export
│   │   ├── Settings/                    paramètres et tarifs
│   │   └── Components/                  cartes, badges, sélecteur, champ décimal
│   └── Resources/                       icône, couleur d'accent, confidentialité
├── MesHeuresBTPTests/                   tests unitaires
└── MesHeuresBTPUITests/                 parcours complet dans le simulateur
```

## Règles de calcul

- **Durée nette** : (fin - début) - pause. Une fin plus tôt que le début (22:00 → 06:00) est
  comptée le lendemain.
- **Heures sup.** : par semaine, du lundi au dimanche, au-delà de la base. Elles sont rattachées au
  jour où la base est dépassée ; une semaine à cheval sur deux mois n'est donc comptée qu'une fois.
- **Majoration** : +25 % jusqu'à la 43e heure, +50 % ensuite. Désactivable dans les paramètres. Avec
  une base de 39 h, les heures 36 à 39 sont comptées au taux normal.
- **Tarifs** : un changement de tarif s'applique aussi aux mois passés.
- L'estimation est indicative et ne remplace pas la fiche de paie.

## Tests

⌘U dans Xcode. Le workflow `.github/workflows/mesheures-ios.yml` les lance aussi sur un Mac de
GitHub à chaque modification et garde les captures d'écran.
