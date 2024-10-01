-- int_organization_payments_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core'],
    enabled = false,
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),

card_usage as (
    select
        {{ dbt_utils.generate_surrogate_key(['profile.last_organization_id' , 'date_trunc(month, cards.created_at)']) }} as unique_key,
        profile.last_organization_id::string as organization_id,
        cards.contractor_id::string as profile_id,
        null as contract_id,
        cards.card_user_id::string as product_id,
        'deel_card' as product_type,
        'ongoing' as service_type,
        cards.is_active,
        date_trunc(month, cards.created_at::timestamp_ntz) as activated_at
    from
        {{ ref('stg_deel_cards__users') }} as cards
        left join {{ ref('stg_deel_public__profile') }} as profile
            on cards.contractor_id = profile.profile_id
    where cards.contractor_id is not null
),

pmt_org_ranges as ( -- union both objects with start and end date
    select
        organization_id,
        min(activated_at)::date as start_date,
        max(activated_at)::date as end_date
    from card_usage
    group by 1
),

combined_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from pmt_org_ranges
    group by 1
),

pmt_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'cor.organization_id']) }} as unique_key,
        d.date,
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
        coalesce(pods.organization_id::text, 'no_organization_attributed') as organization_id,
        'payments' as business_unit,
        count(distinct card.product_id) as deel_cards_active
    from pmt_org_date_spine as pods
        left join card_usage as card
            on pods.unique_key = card.unique_key
    group by all
)

select *
from final
