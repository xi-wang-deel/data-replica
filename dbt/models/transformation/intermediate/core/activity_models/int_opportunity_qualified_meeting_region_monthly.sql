--int_opportunity_qualified_meeting_region_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

{% set opportunity_types = [('New Business', 'new_business'), ('Expansion', 'expansion'),
    ('Cross-Sell', 'cross_sell')] %}

{% set horsemen = ['Marketing', 'AE', 'SDR', 'Partner'] %}

-- Import GTM int/stg tables
with accounts as (
    select * from {{ ref('base_salesforce_deel__accounts') }}
),

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

accounts_enhanced as ( -- Pick out country + segment for accounts so dim country doesn't have to be joined in further down
    select
        a.account_id,
        a.organization_id,
        coalesce(su.region, 'no_region_attributed') as region,
        coalesce(su.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(a.account_company_size_segment, 'no_segment_attributed') as segment
    from accounts as a
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
),

final as ( -- Extract opportunity metrics by reporting month
    select
        date_trunc('month', o.qualified_meeting_date) as reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'ae.region', 'ae.sub_region', 'ae.segment']) }} as unique_key,
        ae.region,
        ae.sub_region,
        ae.segment,
        count(distinct case when o.lifecycle_opportunity_type = 'New Business' then li.opportunity_id end)
            as opportunities_new_business_qualified_meeting,
        sum(case when o.lifecycle_opportunity_type = 'New Business' then li.expected_mrr end) as expected_mrr_new_business_qualified_meeting

    from
        line_items as li
        inner join opportunities as o
            on li.opportunity_id = o.opportunity_id
        inner join accounts_enhanced as ae
            on o.account_id = ae.account_id
    where o.qualified_meeting_date is not null and o.account_id is not null
    group by all
)

select * from final
