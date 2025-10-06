insert into TRANSFORMATION.DEEL_TREASURY.TREASURY_RECONCILIATION_SNAPSHOT(
    reconciliation_id,
    type,
    is_reconciled,
    netsuite_journal_entry_id,
    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    dbt_scd_id,
    dbt_updated_at,
    dbt_valid_from,
    dbt_valid_to
)

select
    reconciliation_id,
    type,
    is_reconciled,
    netsuite_journal_entry_id,
    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    dbt_scd_id,
    dbt_updated_at,
    dbt_valid_from,
    dbt_valid_to

from TRANSFORMATION.DEEL_TREASURY.TREASURY_RECONCILIATIONS_SNAPSHOT