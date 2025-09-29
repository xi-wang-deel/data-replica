-- stg_deel_public__contract_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['contractid', 'contractrequirementid', 'filename']) }} as contract_file_id,
        contractid as contract_id,
        contractrequirementid as contract_requirement_id,
        ownerid as owner_profile_id,

        -- Strings
        filename as file_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'contractfiles') }}
    where "_meta/op" != 'd'
)

select *
from final
