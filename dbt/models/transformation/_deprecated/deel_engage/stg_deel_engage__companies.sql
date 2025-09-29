-- stg_deel_engage__companies

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'company_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as company_id,
        deel_organization_id,

        -- Strings
        name as company_name,
        preferred_locale,
        deel_environment_slug,
        auto_generated_default_tz_name,
        default_timezone_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        switch_to_company_users_by_company_index_at,
        _fivetran_synced


        -- Semi-structured data

    from {{ source('zavvy_public', 'companies') }} as companies
    where
        _fivetran_deleted = false
        -- filtering out test companies
        and not exists (
            select 1
            from {{ ref('stg_deel_engage__company_sample_objects') }} as objects
            where objects.company_id = companies.id
        )
        and not name ilike any ('%test%', '%demo%', '%deel%', '%zavvy%')
)

select *
from final
