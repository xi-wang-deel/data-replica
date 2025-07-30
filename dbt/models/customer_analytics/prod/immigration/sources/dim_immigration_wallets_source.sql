-- dim_immigration_wallets_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'immigration_wallet_id',
    schema = 'ddd_immigration',
    tags = ['ddd', 'ddd_source'],
    enabled = False
  )
}}

with final as (
    select

        -- IDs
        wa.immigration_wallet_id as immigration_wallet_id,
        coalesce(org.organization_uuid, ver.organization_id) as organization_id,
        hp.hris_profile_oid as deel_people_id,
        ca.contract_oid as contract_id,
        ca.case_id as case_id,

        -- Strings
        trim(coalesce(dt.document_type_name, wa.document_name)) as document_type,
        dt.country as hiring_country,
        case
            when ver.expiry_date < current_date then 'EXPIRED'
            when ver.expiry_date < current_date + interval '3 months' then 'EXPIRING'
            else 'ACTIVE'
        end as compliance_status,
        ct.case_type_friendly_name as immigration_case,

        -- Dates
        ver.expiry_date as expiration_date,
        ver.created_at::date as created_date

    from {{ ref('stg_deel_mobility__immigration_wallets') }} as wa
        left join {{ ref('stg_deel_mobility__immigration_wallet_versions') }} as ver
            on wa.latest_version_id = ver.immigration_wallet_version_id
        left join {{ ref('stg_deel_mobility__document_types') }} as dt
            on wa.document_type_id = dt.document_type_id
        left join {{ ref('stg_deel_mobility__cases') }} as ca
            on ver.case_id = ca.case_id
        left join {{ ref('stg_deel_mobility__case_types') }} as ct
            on ca.case_type_id = ct.case_type_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on ca.applicant_id = hp.hris_profile_oid
        left join {{ ref('stg_deel_public__organizations') }} as org
            on hp.organization_id = org.organization_id
    where coalesce(org.organization_uuid, ver.organization_id) is not null
)

select *
from final
