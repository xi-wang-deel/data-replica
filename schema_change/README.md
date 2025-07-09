# Schema Change Instructions

This repository is designed to manage schema changes for multiple databases using SQL files. Follow the instructions below to ensure your schema changes are picked up correctly.

## Directory Structure

Organize SQL files for schema changes in the following directory structure:

```
data/schema_change/migrations/<database_name>/
```

Replace `<database_name>` with the name of the target database (e.g., `raw`, `transformation`).


## File Naming Format

To ensure schema changes are applied in the correct order, name your SQL files using the following format:

```
<sequence_number>__<ticekt_number>_<description>.sql
```

- **`<sequence_number>`**: A V-padded number (e.g., `V.1.1.1`, `V.2.0.0`) that determines the execution order.
- **`<ticekt_number>`**: Your Jira ticket number (e.g., `DP-111`).
- **`<description>`**: A brief, descriptive name for the change (e.g., `add_users_table`).

## Guidelines

1. Create a separate folder for each database under the `migrations` directory if it doesn't exist already.
2. Ensure each SQL file contains a single schema change.
3. Use descriptive names to make it clear what each file does.
4. Avoid skipping sequence numbers to maintain order within each database folder.

## sequence_number rules(V.X1.X2.X3)

Within 1 PR(or for 1 Ticket), You should Number like this:
- **`X1`**: You should take the latest pull from master and pick the next number from the last higest number. If its V.10.X2.X3 on master, pick 11.
- **`X2`**: If there is only 1 sql file, you should pick 1 as value here but if you have multiple files within same directory for same ticket, then number them incrementally for each file.
- **`X3`**: This represenst a very minor chnage. In majority of the cases, its going to be 1. But if you think the change is very minimal in file then you can number this incrementally for each ticket.(Adding cluster keys can be a scenario for its usage)


For any issues or questions, please refer to the documentation or contact @data-platform-oncall-engineers .