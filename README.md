# 🛡️ ExpiryGuard

**Mon frigo, sous surveillance.** Une application Rails 8 (PWA installable) pour suivre les dates de péremption et réduire le gaspillage alimentaire.

## Aperçu

<p>
  <img src="docs/accueil.png" alt="Liste des produits avec code couleur" width="300">
  &nbsp;&nbsp;
  <img src="docs/courses.png" alt="Liste de courses" width="300">
</p>

## Fonctionnalités

- 🎨 Code couleur selon l'urgence : périmé (rouge), bientôt (orange), OK (vert)
- 🧊 Emplacements : frigo, congélateur, placard, avec filtres
- 🔍 Recherche de produits
- ➖➕ Gestion des quantités en un clic
- 🛒 Liste de courses automatique : un produit terminé y part tout seul
- 📱 Installable comme une application (PWA)

## Stack

Ruby on Rails 8 · SQLite · Hotwire (Turbo) · CSS sur mesure · PWA

## Lancer le projet

```bash
bundle install
rails db:migrate
rails s
```

Puis ouvrir http://localhost:3000

## Liste de courses et produits habituels

Quand le dernier exemplaire d'un produit est retiré (ou marqué « terminé »), il est ajouté à la liste de courses, sans doublon. L'appli retient chaque produit ajouté au frigo : un produit ajouté au moins 3 fois en 120 jours, absent du frigo et de la liste, est proposé en un clic dans « Tu en rachètes souvent ».

---

## Idées recettes (IA)

Un bouton propose 2 à 3 recettes avec les produits qui périment dans les 5 prochains jours (les produits déjà périmés sont exclus).

- Activation : définir la variable d'environnement `ANTHROPIC_API_KEY` (le bouton n'apparaît pas sans clé). Modèle modifiable avec `ANTHROPIC_MODEL`.
- Les noms de produits sont du texte saisi par les utilisateurs : ils sont nettoyés, limités en taille et envoyés comme données, jamais comme consignes. La réponse du modèle est validée et nettoyée avant affichage.
- Limite de 5 demandes par heure et par utilisateur pour maîtriser le coût.
- Seuls les noms, quantités, emplacements et jours restants sont envoyés : aucune donnée personnelle.

---

Projet personnel de Sarah Abila, développeuse Full-Stack (Le Wagon, 2026) — [LinkedIn](https://linkedin.com/in/sarah-abila) · [GitHub](https://github.com/Sarah-ABILA)
