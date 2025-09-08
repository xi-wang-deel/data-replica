--stg_deel_peo__peo_variable_compensations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_variable_compensation_id,
        peo_contract_id,
        public_id as variable_compensation_public_id,
        organization_id,

        -- Strings
        title as variable_compensation_title,
        incentive_plan_details,
        rate_type,
        timeline,

        -- Numerics
        amount::number as compensation_amount,

        -- Booleans
        has_incentive_plan,

        -- Dates
        effective_date::timestamp_tz as effective_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as fivetran_synced

        -- Semi-structured data

    from {{ source('deel_peo_stream', 'peo_variable_compensations') }}
    where "_meta/op" != 'd'
)

select *
from final
