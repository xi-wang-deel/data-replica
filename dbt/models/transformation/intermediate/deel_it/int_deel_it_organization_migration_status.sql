-- int_deel_it_organization_migration_status
{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

-- join both deel and hofy organizations -- universe is Hofy orgs. 
-- this count is all the orgs, and for build times, I've decided not to include the status of the org. 
with organizations_joined as (

    select
        hofy_orgs.deel_uuid as organization_uuid,
        deel_orgs.organization_id as deel_organization_id,
        hofy_orgs.id as hofy_organization_id,
        deel_orgs.deel_it_activated_at,
        deel_orgs.is_deel_it_enabled,
        hofy_orgs.first_terms_and_conditions_name,
        hofy_orgs.latest_terms_and_conditions_name,
        coalesce(hofy_orgs.created_at, deel_orgs.created_at) as organization_created_at
    from {{ ref('int_deel_it_organizations') }} as hofy_orgs
        left join {{ ref('int_acquired_organizations_union') }} as deel_orgs
            on hofy_orgs.deel_uuid = deel_orgs.organization_uuid
    where hofy_orgs.status = 'active' -- we simply ignore inactive trial etc. orgs
),

date_spine as (

    select date_day as daily_date
    from {{ ref('int_deel_it_calender') }}
    where
        date_day >= '2024-07-26'::date -- Hofy acquired date, we don't care about before that
        and date_day <= (current_date() + interval '3 years')

),

-- for each day, what are the organizations and their migration status components
daily_org_spine as (

    select
        org.organization_uuid,
        org.deel_organization_id,
        org.hofy_organization_id,
        ds.daily_date,
        org.organization_created_at,
        org.deel_it_activated_at,
        org.first_terms_and_conditions_name,
        org.latest_terms_and_conditions_name,
        org.is_deel_it_enabled
    from organizations_joined as org
        inner join date_spine as ds
            on
                ds.daily_date between org.organization_created_at::date
                and (current_date() + interval '1 years')
),

-- actual logic
migration_logic as (

    select
        organization_uuid,
        deel_organization_id,
        hofy_organization_id,
        daily_date,
        organization_created_at,
        deel_it_activated_at,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        case
            when deel_organization_id is null
                then 'Hofy, not migrated'
            when deel_it_activated_at is not null and daily_date >= deel_it_activated_at::date
                then
                    case
                        when
                            deel_it_activated_at::date > '2025-02-01'
                            and first_terms_and_conditions_name in ('v4.5', 'v4.6')
                            and latest_terms_and_conditions_name = first_terms_and_conditions_name
                            then 'Native Deel IT'
                        when
                            first_terms_and_conditions_name not in ('v4.5', 'v4.6')
                            and latest_terms_and_conditions_name in ('v4.5', 'v4.6')
                            then 'Migrated from Hofy'
                        else 'Manually Investigate (Deel IT Enabled)'
                    end
            when
                first_terms_and_conditions_name not in ('v4.5', 'v4.6')
                and latest_terms_and_conditions_name in ('v4.5', 'v4.6')
                then 'Hofy, signed, to be migrated'
            when
                first_terms_and_conditions_name not in ('v4.5', 'v4.6')
                and latest_terms_and_conditions_name not in ('v4.5', 'v4.6')
                then 'Hofy, not signed, to be migrated'
        end as daily_migration_status
    from daily_org_spine
    where organization_created_at is not null

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['hofy_organization_id', 'daily_date']) }} as unique_key,
        organization_uuid,
        deel_organization_id,
        hofy_organization_id,
        daily_date,
        organization_created_at,
        deel_it_activated_at,
        daily_migration_status,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name
    from migration_logic
    where daily_migration_status is not null

)

select *
from final
