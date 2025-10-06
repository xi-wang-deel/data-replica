-- fact_eor_sow_start_date_changes.sql

{{ config(
    materialized = "table",
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- Primary Key
        unique_key,

        -- IDs
        eor_sow_id,
        eor_contract_id,

        -- Strings
        start_date_change_reason,

        -- Timestamps
        start_date_pushed_at,
        previous_start_date,
        new_start_date

    from {{ ref('int_eor_sow_start_date_changes') }}

)

select *
from final
