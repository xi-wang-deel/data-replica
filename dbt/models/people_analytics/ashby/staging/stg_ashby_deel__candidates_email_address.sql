-- stg_ashby_deel__candidates_email_address

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        organization_id,
        candidate_email_address_updated_at,
        candidate_email_address_created_at,
        candidate_id,

        -- Strings
        email_address,
        normalized_address,

        -- Numerics
        normalizer_version,

        -- Booleans
        is_primary

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'candidate_email_address') }}
    qualify row_number() over (partition by email_address, candidate_id order by is_primary desc) = 1
    -- when an email is flagged as is_primary, they will have another row with the same email as is_primary = false. 
    -- Bad design, should be removed
)

select
    {{ dbt_utils.generate_surrogate_key(['email_address','candidate_id'] ) }} as unique_key,
    *
from final
