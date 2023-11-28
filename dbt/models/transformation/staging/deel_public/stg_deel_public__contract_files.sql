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
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'contractfiles') }}
    where _fivetran_deleted = false
)

select *
from final
