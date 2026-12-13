# Omnicity – API back-end

API Node.js/TypeScript d'Omnicity, une startup de services pour les courtiers immobiliers : scans 3D de logements, home staging virtuel par IA et dossiers de rénovation énergétique.

- **Scans iPhone (RoomPlan)** : lecture de la géométrie 3D (murs, ouvertures, mobilier) et découpage automatique du logement en zones (chambre, cuisine, salon…).
- **Home staging par agent IA** : Claude (tool calling) meuble chaque pièce avec de vrais modèles 3D. L'agent exprime des intentions (« contre ce mur ») et un solveur géométrique calcule les positions, puis valide les contraintes (collisions, portes, fenêtres, plafond).
- **Auto-vérification visuelle** : rendu headless du viewer Three.js via Playwright, renvoyé à l'agent pendant sa planification.
- **Rénovation énergétique** : DPE récupérés via l'API de l'ADEME, extraction structurée par LLM (OpenAI + Zod) et pré-remplissage des formulaires d'aides.

**Stack :** TypeScript · Node.js/Express · Supabase (PostgreSQL, Auth, Storage) · Three.js · API Claude · OpenAI · Playwright · Docker · Fly.io

## Lancer en local

```bash
cp .env.example .env   # renseigner les clés (jamais de secrets dans le code)
npm install
npm run dev            # http://localhost:6300
```

## Multi-user access (administration)

All of this is done from the Supabase dashboard (Table editor > `accounts`); there is no admin UI.

- **Activate a new account**: users can sign up freely and verify their email, but have no access to any
  feature until you set `accounts.approved = true` on their row (found via `accounts.user` = their auth user id).
- **Make someone an admin**: set `accounts.admin = true`. Admins see and edit every project.
- **Share a project** with another user (read + write, no delete, no ownership change): add the project's
  `id` to that user's `accounts.shared_project_ids` array. Remove it from the array to stop sharing.
- A project is otherwise only visible to the user in `projects.created_by`.
- Access rules live in the database (`can_access_project()` + row level security, see
  `supabase/migrations/20261118000000_multi_user_access.sql`); the API queries as the calling user, so they
  apply everywhere. SQL tests: `supabase/tests/`. API tests: `npm test`.
