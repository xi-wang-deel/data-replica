-- fact_cdd1_screenings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with fincrime_group_members as (
    select
        users.email,
        zd_groups.name
    from {{ ref('int_zendesk_support_deel__users') }} as users
        left join {{ ref('stg_zendesk_support_deel__groups_members') }} as groups_members
            on users.user_id = groups_members.user_id
        left join {{ ref('stg_zendesk_support_deel__groups') }} as zd_groups
            on groups_members.group_id = zd_groups.group_id
    where
        zd_groups.name = 'FinCrime Operations'
        and groups_members._fivetran_deleted = false
),

final as (
    select
        es.screening_id,
        es.profile_id,
        es.organization_id,
        es.status,
        es.company_linkedin_url,
        es.personal_linkedin_url,
        es.creator_id,
        es.rejected_by_id,
        es.company_website_url,
        es.comment,
        es.created_at,
        es.updated_at,
        es.rejected_at,
        row_number() over (partition by dp.last_organization_id order by es.created_at asc) as screening_number_per_organization,
        case when screening_number_per_organization > 1 then date_trunc(day, es.created_at)::date end as date_of_screening,
        du.email as reviewer_email,
        iff(fincrime_group_members.name is null, 'Other team', fincrime_group_members.name) as reviewer_team_name
    from
        {{ ref('stg_deel_public__cdd1_screenings') }} as es
        left join {{ ref('dim_profile') }} as dp
            on es.profile_id = dp.profile_id
        left join {{ ref('dim_user') }} as du
            on es.creator_id = du.user_id
        left join fincrime_group_members
            on du.email = fincrime_group_members.email
)

select *
from final
