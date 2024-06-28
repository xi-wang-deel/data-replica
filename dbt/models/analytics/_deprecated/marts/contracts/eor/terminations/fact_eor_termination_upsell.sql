-- fact_eor_termination_upsell.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with final as (

    select

        event_type,
        event_at,
        contract_oid,
        ending_type,
        ending_reason,
        ending_reason_detail,
        csm_call_time

    from {{ ref('int_eor_termination_upsell') }}

)

select *
from final
