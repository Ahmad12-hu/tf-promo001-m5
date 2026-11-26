# Module boutique

Un conteneur nginx qui sert une page HTML. Copie de travail de la mission 4.

## Entrées

| Entrée | Type | Rôle |
|---|---|---|
| nom | string | Nom du conteneur |
| image | string | Référence d'image donnée par la racine |
| reseau | string | Réseau géré à la racine |
| port | number | Port externe (optionnel si publier_port = false) |
| page | string | Contenu HTML |
| cle | string sensible | Clé factice CLE_CLIENT |
| redemarrage | string | Politique de redémarrage |
| publier_port | bool | true par défaut ; false = aucun port publié |

## Sorties

nom, identifiant, adresse (message « aucun port publié » si publier_port = false).

## Évolution M5

Ajout de `publier_port` (true par défaut, donc comportement M4 conservé) et
`port` devient optionnel : une page de statut derrière un proxy n'a pas besoin de port.
