# Chroniva — site web

Première version du site Chroniva, créée à partir du cahier des charges et des maquettes présents dans le dossier parent.

## Lancer le site en local

```powershell
cd F:\projet_perso\Chroniva\site
npm install
npm run dev
```

Puis ouvrir l’adresse locale affichée par Vite.

## Contenu actuel

- Page de présentation responsive avec fonctionnalités, approche et offre gratuite.
- Espace de démonstration avec vue d’ensemble, tâches et planning.
- Ajout et validation des tâches, avec conservation locale dans le navigateur.
- Maquettes et éléments de marque d’origine conservés dans le dossier parent.

## Limites de cette première version

L’espace est une démonstration front-end : les données restent dans le navigateur. L’inscription, l’authentification, la synchronisation multi-appareils, les notifications et le backend Supabase ne sont pas encore connectés.
