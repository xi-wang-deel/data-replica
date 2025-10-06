-- eor_product_signals_syncari.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily'],
    enabled = false
) }}

with eor_organization_signals as ( -- pull in all signals
    select *
    from {{ ref('eor_organization_product_signals') }}
),

peo_organization_signals as ( -- pull in all signals
    select *
    from {{ ref('peo_organization_product_signals') }}
),

organization_signals as (
    select *
    from eor_organization_signals

    union all

    select *
    from peo_organization_signals
),

max_signal_date as ( -- grab max date - representing the most recent creation of signals (only the latest ones will be needed for the final table)
    select max(created_at)::date as max_date
    from organization_signals
),

final as (
    select
        s.unique_key,
        s.sf_account_id,
        s.sf_owner_user_id,
        s.sf_main_poc_id,
        s.organization_id,
        s.organization_name,
        s.referral_name,
        s.signal_names,
        s.count_signals,
        s.unit_details,
        s.recommended_product,
        s.created_quarter,
        s.created_at,
        s.updated_at
    from organization_signals as s
        inner join max_signal_date as msd
            on s.created_at::date = msd.max_date
)

select *
from final
