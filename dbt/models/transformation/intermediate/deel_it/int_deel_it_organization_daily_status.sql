-- int_deel_it_organization_daily_status

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (
    -- Get distinct organizations from staging
    select distinct
        id as organization_id,
        deel_uuid as organization_uuid,
        created_at::date as organization_created_date
    from {{ ref('stg_deel_it_public__organizations') }}
    where status = 'active'
),

date_spine as (
    -- Get dates from calendar
    select date_day
    from {{ ref('int_deel_it_calender') }}
    where
        date_day >= '2020-01-01'::date
        and date_day <= (current_date() + interval '3 years')
),

migration_status_source as (
    -- Get migration status data with selected columns
    select
        hofy_organization_id,
        daily_date,
        deel_organization_id,
        deel_it_activated_at,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        daily_migration_status
    from {{ ref('int_deel_it_organization_migration_status') }}
),

tier_status_source as (
    -- Get tier status data with selected columns
    select
        organization_id,
        daily_date,
        contract_id,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from {{ ref('int_deel_it_organizations_tiers') }}
    --filtering to most relevant contract per day
    where daily_contract_rank = 1
),

final as (
    -- Create daily records and join all status data
    select
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'ds.date_day']) }} as unique_key,
        -- Organization base fields
        org.organization_id,
        org.organization_uuid,
        ds.date_day as daily_date,
        org.organization_created_date,
        -- Migration status fields
        ms.deel_organization_id,
        ms.deel_it_activated_at,
        ms.is_deel_it_enabled,
        ms.first_terms_and_conditions_name,
        ms.latest_terms_and_conditions_name,
        ms.daily_migration_status,
        -- Tier status fields
        ts.contract_id,
        ts.contract_created_date,
        ts.contract_start_date,
        ts.contract_end_date,
        ts.organization_status,
        ts.monthly_seat_price_amount,
        ts.paid_seats,
        ts.contract_term,
        ts.organization_tier
    from organizations as org
        inner join date_spine as ds
            on
                ds.date_day between org.organization_created_date
                and (current_date() + interval '1 years')
        left join migration_status_source as ms
            on
                org.organization_id = ms.hofy_organization_id
                and ds.date_day = ms.daily_date
        left join tier_status_source as ts
            on
                org.organization_id = ts.organization_id
                and ds.date_day = ts.daily_date
    where ds.date_day >= org.organization_created_date
)

select * from final
