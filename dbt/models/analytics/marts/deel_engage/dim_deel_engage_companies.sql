-- dim_zavvy_companies.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with first_assignment as (
    select
        company_id,
        min(created_at) as first_assignment_created_at
    from {{ ref('int_deel_engage_assignments') }}
    group by 1
),

final as (
    select
        companies.company_id,
        companies.deel_organization_id,
        companies.company_name,
        companies.preferred_locale,
        companies.deel_environment_slug,
        companies.auto_generated_default_tz_name,
        companies.default_timezone_name,
        companies.created_at,
        companies.updated_at,
        companies.switch_to_company_users_by_company_index_at,
        companies._fivetran_synced,
        first_assignment.first_assignment_created_at,
        coalesce(company_administrative_infos.is_paying, false) as is_paying
    from {{ ref('stg_deel_engage__companies') }} as companies
        left join {{ ref('stg_deel_engage__misc_company_administrative_infos') }} as company_administrative_infos
            on companies.company_id = company_administrative_infos.company_id
        left join first_assignment
            on companies.company_id = first_assignment.company_id
)

select * from final
