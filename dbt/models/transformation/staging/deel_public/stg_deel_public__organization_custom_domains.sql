-- stg_deel_public__organization_custom_domains.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id::string as custom_domain_id,
        organizationid::string as organization_id,

        -- Strings
        lower(hostname) as custom_domain_name,
        lower(login) as login_type,
        case
            when settings:saml2 is not null
                then 'saml'
            else settings:type::string
        end as sso_type,
        logo as light_mode_logo,
        light_mode_logo_small,
        dark_mode_logo,
        dark_mode_logo_small,
        primarycolor as light_mode_primary_color,
        dark_mode_color_primary as dark_mode_primary_color,
        secondarycolor as secondary_color,

        -- Numerics
        row_number() over (
            partition by custom_domain_id
            order by dbt_valid_from
        ) as version_number,

        -- Booleans
        free as is_domain_free,
        iff(
            coalesce(light_mode_logo, light_mode_logo_small, dark_mode_logo, dark_mode_logo_small) is not null,
            true,
            false
        ) as is_logo_added,
        iff(
            coalesce(light_mode_primary_color, light_mode_logo_small, secondary_color) is not null,
            true,
            false
        ) as is_color_added,
        true as is_custom_domain_added,
        -- to check if all conditions are true
        is_custom_domain_added = true and is_logo_added = true and is_color_added = true as is_setup_completed,
        dbt_valid_to is null as is_most_recent_version,

        -- Dates
        -- Timestamps
        createdat as custom_domain_created_at,
        updatedat as custom_domain_updated_at,
        dbt_valid_from as valid_from,
        dbt_valid_to as valid_to,
        _fivetran_synced as fivetran_synced_at,

        -- Semi-structured data
        settings

    from {{ ref('deel_public__organization_custom_domains_snapshot') }}
    where _fivetran_deleted = false

)

select *
from final
