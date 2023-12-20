--stg_deel_public__platform_fees.sql
{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- IDs
        id as platform_fee_id,
        reference_id,
        contract_id,
        service_report_id,
        period_id,


        -- Strings
        description,
        fee_type,
        reference_type,
        service_report_type,
        currency,
        target_currency,

        -- Numerics
        amount,

        -- Booleans
        consolidate_into_platform_fee,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public','platform_fees') }}
    where _fivetran_deleted = false
)

select *
from final
