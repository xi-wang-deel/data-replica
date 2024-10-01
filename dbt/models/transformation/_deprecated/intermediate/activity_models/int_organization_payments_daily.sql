-- int_organization_payments_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core'],
    enabled = false,
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

card_usage as (
    select
        {{ dbt_utils.generate_surrogate_key(['profile.last_organization_id' , 'cards.created_at::date']) }} as unique_key,
        profile.last_organization_id::string as organization_id,
        cards.contractor_id::string as profile_id,
        null as contract_id,
        cards.card_user_id::string as product_id,
        'deel_card' as product_type,
        'ongoing' as service_type,
        cards.is_active,
        cards.created_at::timestamp_ntz as activated_at
    from
        {{ ref('stg_deel_cards__users') }} as cards
        left join {{ ref('stg_deel_public__profile') }} as profile
            on cards.contractor_id = profile.profile_id
    where cards.contractor_id is not null
),

advance_usage as (
    select
        {{ dbt_utils.generate_surrogate_key(['legal_ent.organization_id' , 'advance.approved_at::date']) }} as unique_key,
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        advance.advance_id::string as product_id,
        'deel_advance' as product_type,
        'one-off' as service_type,
        null as is_active,
        advance.approved_at::timestamp_ntz as activated_at
    from
        {{ ref('int_deel_advances') }} as advance
        left join {{ ref('stg_deel_public__contract') }} as contract
            on advance.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where
        advance.contractor_id is not null
        and advance.approved_at is not null
),

pmt_org_ranges as ( -- union both objects with start and end date
    select
        organization_id,
        min(activated_at)::date as start_date,
        max(activated_at)::date as end_date
    from card_usage
    group by 1

    union all

    select
        organization_id,
        min(activated_at)::date as start_date,
        max(activated_at)::date as end_date
    from advance_usage
    group by 1
),

combined_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from pmt_org_ranges
    group by 1
),

pmt_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'cor.organization_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        cor.organization_id
    from
        date_base as d
        left join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
),

final as ( -- combine date spine and aggregate for product usage KPIs
    select
        pods.unique_key,
        pods.date,
        pods.is_month_last_day_or_now,
        coalesce(pods.organization_id::text, 'no_organization_attributed') as organization_id,
        'payments' as business_unit,
        count(distinct card.product_id) as deel_cards_active,
        count(distinct adv.product_id) as deel_advances_used
    from pmt_org_date_spine as pods
        left join advance_usage as adv
            on pods.unique_key = adv.unique_key
        left join card_usage as card
            on pods.unique_key = card.unique_key
    group by all
)

select *
from final
