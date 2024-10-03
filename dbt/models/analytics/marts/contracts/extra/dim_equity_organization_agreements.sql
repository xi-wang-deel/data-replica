-- dim_equity_organization_agreements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        eoa.equity_organization_agreement_id,
        eoa.public_id,
        eoa.organization_id,
        eoa.file_id,

        -- Strings
        eoa.type,
        eoa.status,
        eoa.created_as_type,
        eoa.exhibit_letter,
        eoa.section_number,

        -- Numbers
        eoa.price_per_eor,
        count(distinct eoahp.hris_profile_id) as count_hris_profiles,

        -- Timestamps
        eoa.created_at,
        eoa.updated_at,
        eoa.signed_at,
        eoa.date_of_msa

    from {{ ref('stg_deel_public__equity_organization_agreements') }} as eoa
        left join {{ ref('stg_deel_public__equity_organization_agreements_hris_profiles') }} as eoahp
            on eoa.equity_organization_agreement_id = eoahp.equity_organization_agreement_id
    group by all
)

select *
from final
