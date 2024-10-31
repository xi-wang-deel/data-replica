-- stg_api__captivateiq_assumptions.sql
{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

with final as (
    select distinct
        -- IDs
        id as captivateiq_assumptions_id,
        employee as captivateiq_employee_id,

        -- Strings
        object,
        payout_currency,
        display_value as captivate_iq_display_value,

        -- Numerics
        -- Booleans
        -- Dates
        start_date as employee_start_date,
        end_date as quota_end_date,

        -- Timestamps
        updated_at as quota_updated_at,

        -- Semi-structured data
        data as captivate_id_meta_data,
        parse_json(replace(data, 'None', 'null')) as parsed_captivate_id_meta_data
    from {{ source('api', 'captivateiq_assumptions') }}
)

select *
from final
