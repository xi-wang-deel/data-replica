-- deel_mobility_immigration_wallets.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'immigration_wallet_id',
    tags = ['hourly']
  )
}}

with documents as (
    select
        documents.document_id,
        documents.owner_id,
        documents.immigration_document_requirement_id,
        documents.author_id,
        case
            when documents.author_id is null then 'Applicant'
            when employee.deel_profile_id is not null then 'Deel Internal'
            when profile.profile_type = 'client' then 'Client'
            else 'Applicant'
        end as document_uploaded_by
    from
        {{ ref('stg_deel_mobility__documents') }} as documents
        left join {{ ref('stg_deel_public__profile') }} as profile
            on documents.author_id = profile.profile_uuid
        left join {{ ref('int_deel_employees') }} as employee
            on profile.profile_id = employee.deel_profile_id
),

final as (
    select
        wallet.immigration_wallet_id,
        wallet.version,
        wallet.created_at,
        wallet.document_type_id,
        d_types.country as document_type_country,
        versions.case_id,
        versions.document_id,
        versions.has_expiration,
        versions.expiry_date,
        versions.created_at as last_version_created_at,
        documents.owner_id,
        documents.author_id,
        documents.document_uploaded_by,
        requirements.description as immigration_document_requirement_description,
        requirements.requirement_type as immigration_document_requirement_type,
        countries.country as country_requirements_country,
        p_types.process_type_name

    from
        {{ ref('stg_deel_mobility__immigration_wallets') }} as wallet
        left join {{ ref('stg_deel_mobility__immigration_wallet_versions') }} as versions
            on wallet.latest_version_id = versions.immigration_wallet_version_id
        left join {{ ref('stg_deel_mobility__document_types') }} as d_types
            on versions.document_type_id = d_types.document_type_id
        left join documents
            on versions.document_id = documents.document_id
        left join {{ ref('stg_deel_mobility__immigration_document_requirements') }} as requirements
            on documents.immigration_document_requirement_id = requirements.immigration_document_requirement_id
        left join {{ ref('stg_deel_mobility__country_requirement_processes') }} as r_proc
            on requirements.country_requirement_process_id = r_proc.country_requirement_process_id
        left join {{ ref('stg_deel_mobility__country_requirements') }} as countries
            on r_proc.country_requirement_id = countries.country_requirement_id
        left join {{ ref('stg_deel_mobility__process_types') }} as p_types
            on r_proc.process_type_id = p_types.process_type_id
)

select *
from final
