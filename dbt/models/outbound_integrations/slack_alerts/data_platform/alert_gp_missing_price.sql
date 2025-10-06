-- alert_gp_missing_price.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    le.legal_entity_id,
    le.name,
    pgp.funding_fee,
    pgp.off_cycle_fee_flat,
    pgp.off_cycle_fee_per_employee,
    pgp.global_rerun_fee_flat,
    pgp.reports_fee_per_hour,
    pgp.treasury_fee
from {{ ref('stg_deel_public__pricing_gp') }} as pgp
    left join {{ ref('stg_deel_public__pricing_applied') }} as pa on pgp.pricing_id = pa.pricing_id
    left join {{ ref('stg_deel_public__legal_entities') }} as le on pa.legal_entity_id = le.legal_entity_id
where (
    pgp.funding_fee is null
    or pgp.off_cycle_fee_per_employee is null
    or pgp.off_cycle_fee_flat is null
    or pgp.global_rerun_fee_flat is null
    or pgp.reports_fee_per_hour is null
    or pgp.treasury_fee is null
)
