# Parcours commande → consultation → fermeture → crédit

```mermaid
sequenceDiagram
    actor P as Parent
    participant CC as CalendarController
    participant OS as OrderService
    participant OC as OrdersController Admin
    participant DM as DailyMenusController Admin
    participant CS as CreditService
    participant DB as ApplicationDbContext

    P->>CC: Choisit un repas pour son enfant approuvé
    CC->>OS: PlaceOrderAsync(parentId, childId, date, mealId, extraPortion)
    OS->>DB: Enfant approuvé ? Journée ouverte ? Repas actif ?
    OS->>DB: Règle 8 h 30 + une seule commande active/jour
    OS->>DB: Enregistre la commande (prix copiés au total)
    DB-->>OS: Commande active
    OS-->>CC: Confirmation

    actor A as Administrateur
    A->>OC: Commandes du jour (date)
    OC->>DB: Commandes actives + totaux par repas
    DB-->>OC: Tableau lecture seule

    A->>DM: Ferme la journée (raison obligatoire)
    DM->>CS: Fermeture du jour
    CS->>DB: Annule les commandes actives du jour
    loop Chaque commande annulée
        CS->>DB: Crée un crédit (un seul remboursement par commande)
    end
    CS->>DB: Met à jour le solde du parent
    DB-->>CS: Crédits enregistrés
    CS-->>DM: Nombre de commandes remboursées
    DM-->>A: Message de succès
    P->>DB: Consulte son solde de crédit
```

## Étapes expliquées

1. **Commande du parent** — le parent choisit un repas pour un enfant approuvé. Le service vérifie l'état de l'enfant, de la journée et du repas, applique la règle de 8 h 30 et garantit une seule commande active par jour ; le total est recalculé côté serveur.
2. **Consultation admin** — l'administrateur ouvre les commandes du jour : enfant, classe, repas, portion supplémentaire, allergies et préférences pour la cuisine, totaux par repas. La page est en lecture seule.
3. **Fermeture exceptionnelle** — l'administrateur ferme la journée avec une raison obligatoire. Les commandes actives du jour sont annulées.
4. **Crédit** — chaque commande annulée donne lieu à un crédit sur le solde du parent ; un seul remboursement par commande, garanti par le service et l'index unique en base. Le parent consulte son solde lors de sa prochaine visite.

## Règles de délai (`OrderService`)

- Jour passé : commande et modification refusées.
- Jour même : possible avant 8 h 30, refusé après.
- Jour futur : libre, la règle de 8 h 30 ne vise que le jour même.
