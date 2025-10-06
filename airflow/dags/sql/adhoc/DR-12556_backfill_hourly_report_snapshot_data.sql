insert into transformation.deel_public.deel_public__hourly_report_snapshot
select
    hourly_report_id as id,
    contract_id,
    invoice_id,
    shield_source_invoice_id,
    shield_source_contract_id,
    reporter_profile_id as reporter_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    invoice_report_category_id,
    service_report_id,

    reported_at as when,
    is_confirmed as confirmed,
    description,
    status,

    bonus_amount as bonus,
    amount,
    total,
    revenue,
    currency,

    filename,
    deel_commission,
    title,
    review_reason,
    reviewed_at,
    type,
    accounting_integrations_data,

    created_at,
    delete_reason,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    dbt_scd_id,
    TO_TIMESTAMP_NTZ(dbt_updated_at) as dbt_updated_at,
    TO_TIMESTAMP_NTZ(dbt_valid_from) as dbt_valid_from,
    TO_TIMESTAMP_NTZ(dbt_valid_to) as dbt_valid_to
from transformation.deel_public.hourly_report_snapshot
;
