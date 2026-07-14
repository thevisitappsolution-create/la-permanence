# PRD — La Permanence
### Le jeu mobile qui apprend aux Français à connaître leurs droits

**Version :** 1.0 · **Date :** 14 juillet 2026 · **Statut :** concept validé par prototypes jouables

---

## 1. Vision et problème

### 1.1 Le problème
Trop de personnes subissent au quotidien des situations illégales — dans leur vie professionnelle comme privée — sans le savoir : heures travaillées non payées, retenues sur salaire abusives, CDD en boucle sur des postes permanents, licenciements irréguliers, discriminations. Elles ne se défendent pas parce qu'elles ignorent leurs droits, confondent ce qui est *injuste* avec ce qui est *illégal*, et trouvent les textes de loi indigestes.

### 1.2 La vision
Un jeu mobile d'enquête juridique où le joueur incarne le défenseur d'une permanence juridique de quartier. Chaque cas est inspiré de vraie jurisprudence. En jouant, l'utilisateur acquiert trois réflexes que l'école ne lui a jamais donnés :
1. **Trier les faits** — distinguer ce qui compte juridiquement de ce qui est seulement émotionnel.
2. **Distinguer l'injuste de l'illégal** — dans les deux sens.
3. **Connaître le rapport de force** — ce que dit la loi, ce que dit le juge, et ce que ça coûte à celui qui triche.

### 1.3 Ce que l'app n'est pas
- **Pas un conseil juridique.** L'app fait de l'information et de la pédagogie juridique. Disclaimer visible au premier lancement et dans chaque fiche, avec renvoi vers les ressources réelles (inspection du travail, Défenseur des droits, permanences gratuites, conseils départementaux d'accès au droit).
- **Pas un cours de droit.** Aucun par-cœur d'articles : la connaissance s'acquiert par les cas et se retient par la révision contextuelle.

---

## 2. Personas utilisateurs

| Persona | Profil | Besoin | Usage type |
|---|---|---|---|
| **Le précaire actif** | 20-35 ans, CDD/intérim/service, premier emploi | Savoir si ce qu'il vit est normal | Sessions courtes le soir, recherche dans le mémo quand un problème réel survient |
| **Le salarié installé** | 30-50 ans, CDI, vit un conflit (licenciement, harcèlement, grossesse) | Comprendre ses options avant de consulter | Arrive souvent via une recherche liée à son problème |
| **Le curieux ludique** | Tout âge, aime les jeux de réflexion et quiz | Se divertir en apprenant quelque chose d'utile | Joue quotidiennement, moteur de la rétention et du bouche-à-oreille |
| **L'étudiant** | Lycée/études, prépa concours, L1 droit | Réviser le droit du travail de façon vivante | Usage intensif du mémo et de la révision espacée |

---

## 3. Concept du jeu

**Titre de travail :** *La Permanence* (alternatives : *Objection !*, *Ayez le réflexe*).

Le joueur tient une permanence juridique de quartier. Des personnages récurrents (voir §6) viennent raconter leurs situations. Le joueur les interroge, identifie les irrégularités, les fonde juridiquement, estime les sanctions et rend son verdict. Chaque cas résolu débloque des fiches de droit dans un mémo personnel, consultable à tout moment — y compris hors du jeu, face à une situation réelle.

**Piliers de game design :**
- **Le doute est le gameplay.** Les pièges vont dans les deux sens : des faits choquants mais légaux, des faits anodins mais illégaux.
- **Le client peut avoir tort.** Le jeu récompense la lucidité, pas la complaisance (badge « Lucidité » sur les cas sans irrégularité).
- **Chaque cas est vrai.** Inspiré d'un arrêt réel, sourcé (Légifrance + numéro d'arrêt), vulgarisé.
- **Le tampon est la signature.** Le coup de tampon incliné ILLÉGAL / LÉGAL est le moment de feedback central, sonore et visuel.

---

## 4. Boucle de jeu — 6 phases

Validée par 5 prototypes jouables (voir annexe A).

| Phase | Ce que fait le joueur | Ce qu'il apprend |
|---|---|---|
| **1. Le client** | Lit le récit du personnage (ton oral, subjectif, en serif italique) | Immersion, contexte émotionnel |
| **2. Interrogatoire** | Dépense 3 points d'action parmi 5-6 questions ; certaines révèlent des faits clés (icône clé), d'autres sont des fausses pistes | Trier les faits pertinents |
| **3. Analyse** | Sélectionne les faits illégaux parmi tous les faits collectés ; il peut n'y en avoir aucun | Distinguer injuste et illégal ; ne pas diluer un dossier |
| **4. Fondement** | Associe chaque irrégularité au bon article parmi 3 propositions (distracteurs plausibles) | Mémorisation contextuelle des textes |
| **5. Sanction** | Estime ce que risque l'employeur (QCM d'ordres de grandeur) sur les trois plans : réparation au salarié / amende / pénal | Le rapport de force réel ; les montants marquants (3 750 €, 45 000 €, 3 ans de prison, ×5 pour les personnes morales) |
| **6. Verdict** | Découvre l'issue de l'affaire réelle qui a inspiré le cas + débloque 1-2 fiches de droit | Jurisprudence vulgarisée, ancrage |

Sur les cas « expert », la phase 4 devient une phase **Conseil** : que dire au client, y compris quand il n'a pas de dossier (avec options volontairement frauduleuses à refuser — dimension éthique).

**Durée d'un cas :** 5 à 8 minutes. **Scoring :** questions clés (+1), faits (bons − faux positifs), fondements (+2), sanctions (+1), converti en 1-3 étoiles. Cas rejouables.

---

## 5. Systèmes de progression et de mémorisation

### 5.1 Progression
- **XP et grades :** stagiaire → collaborateur → avocat → ténor du barreau. Les grades déverrouillent les chapitres avancés.
- **Étoiles par cas** (1-3), cas rejouables pour améliorer son score.
- **Badges :** « Lucidité » (cas sans irrégularité résolu), « Sans faute », « Juste Prix » (toutes sanctions estimées), série de jours consécutifs.
- **Difficulté croissante :** plus de questions que de points d'action, pièges multiples, clients qui se trompent, qui mentent, ou qui ont entièrement tort ; jurisprudence évolutive (ex. abandon de poste avant/après 2023).

### 5.2 Le Mémo du droit (rétention et valeur d'usage réel)
- Chaque cas débloque des **fiches** : intitulé vulgarisé, article exact, jurisprudence en une phrase, bloc **« Ce que ça coûte »** (réparation / amende / pénal), lien Légifrance, contacts utiles.
- **Révision espacée** (type Anki) : chaque fiche a un score de maîtrise qui décroît avec le temps ; révision quotidienne de 3 questions sous forme de **rappels de cas** (micro-situations nouvelles, jamais du par-cœur).
- **Jauges de maîtrise par thème** (salaire, licenciement, discrimination…).
- **Recherche plein texte** dans le mémo : l'app reste utile face à une situation réelle (« caution salaire » → fiche + article + montants + contacts).

### 5.3 Stockage
Profil local (jeu hors ligne) + synchronisation cloud (compte) : fiches, maîtrise, historique, série. Conformité RGPD (voir §10).

---

## 6. Le guide et le casting de personnages

### 6.1 La mascotte-guide : « Tampon »
Un petit **tampon encreur vivant** — poignée en bois, corps d'encre, deux yeux ronds, expressions simples. C'est l'incarnation de l'élément signature du jeu (le coup de tampon LÉGAL/ILLÉGAL).

**Rôles dans l'app :**
- **Onboarding :** Tampon accueille le joueur, explique la permanence et les phases.
- **Navigation :** il introduit chaque nouveau cas (« Un nouveau client t'attend… ») et chaque nouveau chapitre.
- **Feedback :** il tamponne les verdicts, saute de joie sur un sans-faute, grimace sur un piège.
- **Révision :** c'est lui qui apporte les 3 questions du jour (notification illustrée).
- **Pédagogie :** ses bulles portent les rappels de règles et les mises en garde (« Attention, ton client mélange peut-être injuste et illégal… »).

Déclinaisons requises : 8-10 poses/expressions (neutre, accueil, réflexion, victoire, grimace, alerte, sommeil pour la série perdue, lecture pour le mémo), + version silhouette pour l'icône d'app.

### 6.2 Les 10 clients récurrents
Principe : un **casting fixe de 10 personnages** réutilisés à travers les cas et les chapitres, comme la clientèle d'un quartier. Chacun a un profil qui **matche naturellement les problématiques juridiques** qu'il porte, et l'ensemble reflète la diversité réelle des victimes d'abus : âges, origines, morphologies, situations. Les personnages reviennent (« Léa revient te voir, elle a changé d'employeur… »), ce qui crée de l'attachement et permet des arcs narratifs.

| # | Personnage | Représentation visuelle | Thématiques de cas portées |
|---|---|---|---|
| 1 | **Léa, 24 ans** — serveuse | Jeune femme, cheveux attachés, tablier | Temps de travail effectif, heures non payées, pourboires, sanctions pécuniaires, travail dissimulé |
| 2 | **Karim, 31 ans** — commercial | Homme d'origine maghrébine, chemise, sacoche | Licenciement, faute grave, mutation, clause de mobilité, discrimination à l'embauche |
| 3 | **Nadia, 27 ans** — caissière, mère célibataire | Femme, gilet de caisse, badge | CDD successifs, requalification, temps partiel subi, prime de précarité |
| 4 | **Julie, 33 ans** — cadre, enceinte | Femme enceinte (grossesse visible évoluant selon les cas), blazer | Discrimination liée à la grossesse, congé maternité, retour de congé, agissement sexiste |
| 5 | **Robert, 58 ans** — ouvrier | Homme âgé, cheveux gris, bleu de travail | Discrimination liée à l'âge, inaptitude, pénibilité, préretraite forcée, rupture conventionnelle sous pression |
| 6 | **Awa, 36 ans** — aide-soignante | Femme noire, blouse médicale | Heures supplémentaires, repos, harcèlement moral, discrimination, secteur du soin |
| 7 | **Marc, 45 ans** — agent logistique | Homme en situation d'obésité, polo d'entrepôt | Discrimination liée à l'apparence physique (critère de l'art. L1132-1), visite médicale, aménagement de poste, port de charges |
| 8 | **Rosa, 52 ans** — femme de ménage | Femme immigrée hispanophone, foulard de travail | Travail dissimulé, salaire sous le minimum, contrat non remis/non compris, exploitation des travailleurs étrangers |
| 9 | **Théo, 22 ans** — alternant | Jeune homme en situation de handicap (fauteuil ou canne selon les cas), sweat d'école | Stage/alternance abusifs, RQTH, aménagements raisonnables, gratification, période d'essai |
| 10 | **Mathis, 29 ans** — développeur | Homme, style décontracté | Discrimination liée à l'orientation sexuelle, outing, harcèlement, télétravail, déconnexion |

**Règles de représentation (charte à annexer au brief illustrateur) :**
- Style **vectoriel flat / papier découpé**, palette limitée au thème (voir §7) : économique, chaleureux, et il met tous les corps à égalité de traitement graphique.
- Chaque personnage : buste dans un cercle, **4 expressions** (neutre, inquiet, en colère, soulagé) + 1 pose en pied pour les écrans de verdict.
- **Dignité absolue :** les caractéristiques (poids, âge, origine, handicap, grossesse) sont représentées avec justesse et sans caricature. Elles sont parfois le sujet du cas (discrimination), parfois pas du tout (Marc peut venir pour un problème de CDD qui n'a rien à voir avec son poids) — c'est ce qui évite l'effet « personnage-quota ».
- **Système modulaire** : visages, coiffures, tenues déclinables pour générer des figurants secondaires au-delà des 10 récurrents.
- Relecture sensibilité avant production (interne + retours de personnes concernées).

### 6.3 Présence des illustrations dans l'app
Les images ne sont pas décoratives, elles portent la navigation et l'émotion :
- **Écran d'accueil / cabinet :** Tampon + vignettes des clients en attente devant la porte.
- **Chaque cas :** avatar du client avec expression évoluant selon la phase (inquiet → soulagé/en colère au verdict).
- **Transitions de chapitre :** illustration pleine largeur (la salle d'attente se remplit, le cabinet s'agrandit avec les grades).
- **Mémo :** Tampon en bibliothécaire ; chaque fiche porte la vignette du client du cas d'origine (ancrage mémoriel : on se souvient de « la fiche de Léa »).
- **Révision quotidienne :** notification et écran portés par Tampon.
- **Boutique de packs :** chaque pack thématique a son visuel (immeuble pour le logement, caddie pour la conso…).

---

## 7. Direction artistique

**Thème « dossier judiciaire moderne »** — validé par maquettes.

| Élément | Choix | Justification |
|---|---|---|
| Fond | Papier crème `#F6F1E7` | Chaleur, lisibilité, différenciation vs apps éducatives bleues/vertes |
| Encre | Bleu nuit `#1E2B45` | Sérieux sans austérité ; sert de couleur de contour du device et des CTA |
| Accent | Rouge tampon `#C24A2E` | Alerte, ILLÉGAL, éléments actifs |
| Validation | Vert verdict `#2E7D5B` | LÉGAL, réussite |
| Secondaire | Or `#C99B3F` (étoiles), kraft `#E8DCC3` (onglets, avatars) | Ambiance dossier |
| Typo « voix » | Serif expressive (Fraunces ou Recoleta) | Titres + **paroles des clients en italique** : humanité, distinction cognitive subjectif/objectif |
| Typo UI | Sans géométrique (Outfit ou Inter) | Faits, articles, interface : lisibilité |
| Signature | **Tampons inclinés** LÉGAL / ILLÉGAL avec son et léger « choc » haptique | Moment de dopamine identifiable |
| Mode sombre | Encre de nuit / papier gris-bleu | Usage du soir majoritaire |

---

## 8. Contenu MVP

### 8.1 Périmètre
**Un seul thème, profond : le droit du travail.** 3 chapitres × 10 cas = **30 cas** (~4-6 h de jeu premier passage, rejouable, + révision quotidienne infinie).

| Chapitre | Thème | Difficulté | Exemples de cas |
|---|---|---|---|
| 1 | Salaire et temps de travail | Facile → moyen | Léa (temps effectif, caution), heures sup, pauses, SMIC, pourboires, travail dissimulé |
| 2 | Contrats et ruptures | Moyen → difficile | Nadia (CDD), Karim (faute grave), période d'essai, rupture conventionnelle, Thomas (abandon de poste — le client a tort) |
| 3 | Discriminations et harcèlement | Difficile → expert | Julie (grossesse), Awa, Marc (apparence), Théo (handicap), Mathis (orientation), Robert (âge) |

### 8.2 Gabarit de cas (spécification de contenu)
Chaque cas est un fichier structuré (JSON) contenant :
1. **Personnage** (référence au casting) + expression par phase.
2. **Récit client** (80-120 mots, ton oral, 1re personne).
3. **5-6 questions** : 2-3 clés (fait révélé + flag), 2-3 fausses pistes ; coût 1 PA chacune, budget 3 PA.
4. **4-6 faits** avec statut légal/illégal et **explication du piège** pour chaque fait légal-mais-choquant.
5. **1-3 irrégularités**, chacune avec 3 fondements proposés (1 correct + 2 distracteurs plausibles) et libellés vulgarisés.
6. **Sanctions** (nouveau champ) : les 3 plans — réparation salarié / amende (dont ×5 personne morale, récidive) / pénal — avec QCM d'estimation.
7. **Verdict** : issue de l'affaire réelle, jurisprudence vulgarisée en 2-3 phrases.
8. **Fiches débloquées** (1-2) : intitulé, article, résumé une phrase, bloc « Ce que ça coûte », lien Légifrance, contacts.
9. **Sources** : références Légifrance + numéros d'arrêts + date de dernière vérification juridique.

### 8.3 Variantes de gameplay validées par les prototypes
- Cas standard 2 irrégularités (Léa, Karim).
- Cas 3 irrégularités / 3 fondements (Nadia).
- Cas « faisceau d'indices » où sélectionner un fait légal affaiblit le dossier (Julie).
- Cas « zéro irrégularité » + phase Conseil + badge Lucidité (Thomas).

---

## 9. Modèle économique

**Freemium : gratuit financé par la pub récompensée + packs payants + abonnement optionnel.**

| Brique | Détail |
|---|---|
| **Gratuit** | Les 30 cas du thème Travail + mémo + révision quotidienne |
| **Pub récompensée uniquement** | Volontaire : regarder une pub = 1 indice, 1 PA bonus, ou rejouer immédiatement un cas raté. **Aucune interstitielle** (préserve l'immersion narrative). **Filtrage des catégories d'annonceurs** : exclusion des officines juridiques douteuses, crédit conso agressif, paris — la crédibilité civique de l'app est un actif |
| **Packs payants** | Thèmes suivants à 4-6 € les 30 cas : *Logement et bail* (priorité 1), *Consommation et litiges*, *Famille et séparation*, *Vie numérique et vie privée* |
| **Abonnement Premium** (2-3 €/mois) | Sans pub, révision illimitée, statistiques avancées, accès anticipé aux nouveaux cas |

---

## 10. Conformité, éthique et validation juridique

- **Information ≠ conseil :** disclaimer au premier lancement, dans chaque fiche et dans les CGU. Renvoi systématique vers les ressources réelles (inspection du travail, Défenseur des droits, CDAD, permanences gratuites, syndicats).
- **Pipeline de validation :** chaque cas est (1) rédigé sur la base d'un arrêt réel, (2) vérifié sur Légifrance, (3) **relu par un juriste partenaire** (avocat en droit social ou enseignant-chercheur), (4) daté. Objectif : convention avec un cabinet ou une clinique juridique universitaire (crédit visible dans l'app = caution de crédibilité).
- **Maintenance du droit :** revue trimestrielle des fiches (montants d'amendes, barèmes, réformes — ex. présomption de démission 2023). Bandeau « vérifié le JJ/MM/AAAA » sur chaque fiche ; possibilité de pousser un correctif de contenu sans mise à jour de l'app (contenu servi côté serveur).
- **RGPD :** compte optionnel (jeu possible en local), données minimales (email, progression), hébergement UE, pas de revente de données ; la régie pub doit fonctionner en mode consentement explicite (TCF).
- **Ton :** les situations dures (harcèlement, discrimination) sont traitées avec sérieux ; jamais d'humour aux dépens des victimes. Le style illustré maintient la bonne distance de fiction.

---

## 11. Stack technique suggérée

| Couche | Choix | Pourquoi |
|---|---|---|
| App | **Flutter** (ou React Native) | Un code iOS + Android, très adapté aux UI custom (tampons, animations) |
| Contenu | Cas en **JSON versionnés**, servis par API (Supabase ou Firebase) | Correctifs juridiques sans redéploiement, A/B testing de cas |
| Local | SQLite / stockage local + sync compte | Hors-ligne d'abord |
| Révision espacée | Algorithme type SM-2 simplifié côté client | Simple, éprouvé |
| Analytics | Événements par phase (taux de réussite par question/fait/fondement) | Calibrer la difficulté des pièges |
| Pub | Régie avec pub récompensée + filtrage catégories (AdMob ou équivalent) | Voir §9 |

---

## 12. KPIs

- **Activation :** % de nouveaux joueurs terminant le cas 1 (> 80 %) et le chapitre 1 (> 40 %).
- **Rétention :** J1 > 40 %, J7 > 20 %, J30 > 10 % ; % d'utilisateurs faisant la révision quotidienne.
- **Pédagogie :** score moyen de maîtrise à 30 jours ; taux de réussite des rappels de cas sur fiches anciennes (mesure réelle de rétention).
- **Valeur d'usage réel :** nombre de recherches dans le mémo hors session de jeu ; clics vers Légifrance et ressources.
- **Monétisation :** taux d'opt-in pub récompensée, conversion packs, conversion premium.

---

## 13. Risques et parades

| Risque | Parade |
|---|---|
| Erreur juridique dans un cas | Pipeline de relecture juriste + datation + correctif serveur immédiat + bouton « signaler une erreur » |
| Le droit évolue et le contenu périme | Revue trimestrielle contractualisée avec le juriste partenaire ; le cas Thomas montre qu'on peut même en faire du gameplay (avant/après réforme) |
| Confusion info/conseil (risque réputationnel et légal) | Disclaimers, renvois systématiques, jamais de recommandation individualisée |
| Coût de production du contenu | Gabarit JSON industrialisé (validé sur 5 cas), système d'illustration modulaire |
| Sensibilité de la représentation des personnages | Charte de représentation (§6.2), relecture sensibilité |
| Pub dégradant la crédibilité | Récompensée uniquement + filtrage des catégories |

---

## 14. Roadmap

| Phase | Durée indicative | Livrables |
|---|---|---|
| **P0 — Contenu pilote** | 4-6 sem. | 10 cas du chapitre 1 rédigés au gabarit + validés juriste ; brief illustrateur (Tampon + 10 personnages) |
| **P1 — Prototype** | 6-8 sem. | Boucle de jeu complète (6 phases), 10 cas jouables, tests utilisateurs (10-15 personnes) |
| **P2 — MVP** | 8-10 sem. | 30 cas, mémo + révision espacée, comptes/sync, pub récompensée, stores |
| **P3 — Lancement** | — | ASO, presse (angle civique : « l'app qui apprend aux Français leurs droits »), partenariats (syndicats étudiants, missions locales, cliniques juridiques) |
| **P4 — Extension** | +3 mois | Pack Logement, mode duel entre amis, premium |

---

## Annexe A — Les 5 cas prototypés

| Cas | Personnage | Difficulté | Irrégularités (fondements) | Pièges | Fiches débloquées |
|---|---|---|---|---|---|
| **A1. La mise en place** | Léa | Facile | Temps de travail effectif non payé (L3121-1) ; retenue « caution » = sanction pécuniaire (L1331-2) | Le cri isolé du patron : choquant mais légal (deviendrait du harcèlement si répété) | Temps de travail effectif ; Sanctions pécuniaires. Sanctions : rappel 3 ans (L3245-1), amende 3 750 € (L1334-1), travail dissimulé 45 000 € / 3 ans (L8224-1), indemnité 6 mois (L8223-1) |
| **A2. La faute introuvable** | Karim | Difficile | Refus de mutation ≠ faute sans clause de mobilité (art. 1193 c. civ., jurisprudence Raquin 1987) ; délai de convocation < 5 jours ouvrables (L1232-2) | Mise à pied conservatoire : légale ; ancienneté ne protège pas ; « faute grave = pas de préavis » est le principe même | Modification du contrat ; Procédure de licenciement |
| **A3. La caissière permanente** | Nadia | Moyen | CDD sur poste permanent (L1242-1) ; délai de carence non respecté (L1244-3) ; prime de précarité non versée (L1243-8) | La fin d'un CDD à son terme est légale | Requalification CDD→CDI ; Prime de précarité |
| **A4. La promotion reportée** | Julie | Difficile | Mesures défavorables liées à la grossesse (L1132-1, preuve aménagée L1134-1) ; agissement sexiste (L1142-2-1) | La réorganisation des équipes relève du pouvoir de direction — l'invoquer affaiblit le dossier | Discrimination grossesse ; Agissement sexiste |
| **A5. Le faux bon plan** | Thomas | Expert | **Aucune** — présomption de démission après abandon de poste (L1237-1-1, réforme 2022-2023), procédure respectée | Tout le cas est un piège ; option frauduleuse (certificat antidaté) à refuser ; badge Lucidité | Abandon de poste et présomption de démission |

*Tous les fondements et montants cités doivent être re-vérifiés sur Légifrance et validés par le juriste partenaire avant production (voir §10).*

## Annexe B — Brief express illustrateur

1. **Tampon** (mascotte) : tampon encreur vivant, 8-10 poses, style flat papier découpé, palette §7.
2. **10 personnages récurrents** (§6.2) : buste en cercle × 4 expressions + 1 pose en pied chacun = 50 assets ; système modulaire pour figurants.
3. **6 illustrations d'ambiance** : cabinet (3 niveaux de grade), salle d'attente, bibliothèque du mémo, écran de révision.
4. **Kit UI** : tampons LÉGAL/ILLÉGAL, étoiles, badges (Lucidité, Sans faute, Juste Prix, série), icônes de chapitres et de packs.
