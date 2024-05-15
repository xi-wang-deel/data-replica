-- equity_organization_agreements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['hourly'],
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['eoa.equity_organization_agreement_id', 'eoahp.hris_profile_id', 'eoa.organization_id']) }}
            as unique_key,
        eoa.equity_organization_agreement_id,
        eoa.public_id,
        eoa.organization_id,
        eoa.file_id,
        eoahp.hris_profile_id,


        -- Strings
        eoa.type,
        eoa.status,
        eoa.created_as_type,
        eoa.exhibit_letter,
        eoa.section_number,

        -- Booleans
        hris.is_equity_enabled_eor_profile,
        eeo.is_enabled_as_deel_grant,
        eeo.is_enabled_as_direct_grant,

        -- Numbers
        eoa.price_per_eor,

        -- Dates
        eeo.enabled_as_direct_grant_date,
        eeo.disabled_as_direct_grant_date,
        eeo.enabled_as_deel_grant_date,
        eeo.disabled_as_deel_grant_date,

        -- Timestamps
        eoa.created_at,
        eoa.updated_at,
        eoa.signed_at,
        eoa.date_of_msa

    from {{ ref('stg_deel_public__equity_organization_agreements') }} as eoa
        left join {{ ref('stg_deel_public__equity_organization_agreements_hris_profiles') }} as eoahp
            on eoa.equity_organization_agreement_id = eoahp.equity_organization_agreement_id
        left join {{ ref('int_deel_hr__hris_profiles') }} as hris
            on eoahp.hris_profile_id = hris.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_organizations') }} as eeo
            on eoa.organization_id = eeo.organization_id
)

select *
from final
