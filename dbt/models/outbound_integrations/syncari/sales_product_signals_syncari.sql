-- sales_product_signals_syncari.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari'
) }}

-- Todo: No tag is specified as this will be manually updated for now. We will need to set up a quarterly schedule.

with signals as ( -- pull in all signals
    select *
    from {{ ref('sales_product_signals') }}
),

max_signal_date as ( -- grab max date - representing the most recent creation of signals (only the latest ones will be needed for the final table)
    select max(created_at) as max_date
    from signals
),

final as (
    select
        s.unique_key,
        s.signal_id,
        s.sf_account_id,
        s.sf_owner_user_id,
        s.sf_main_poc_id,
        s.organization_id,
        s.organization_name,
        s.signal_name,
        s.unit_ct,
        s.unit_details,
        s.recommended_product,
        s.created_at,
        s.updated_at
    from signals as s
        inner join max_signal_date as msd
            on s.created_at = msd.max_date
)

select *
from final
