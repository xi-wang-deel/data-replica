{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"],
) }}

with base as (
    select
        r.revenue_id,
        r.revenue_date,
        r.revenue_stream_id,
        r.ref_id,
        r.invoice_id,
        r.team_id,
        r.profile_id,
        r.organization_id,
        r.organization_created_date,
        r.profile_created_date,
        iff(to_char(r.revenue_date, 'YYYY-MM') = to_char(first_value(r.revenue_date) over (partition by r.organization_id order by r.revenue_date),'YYYY-MM'), true, false) as is_new_company,
        r.revenue_in_usd
    from
        {{ ref('fact_revenues_history') }} r
        join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = r.revenue_stream_id
    where
        r.stop_date is null
),

last_profile_activity as (
    select distinct
        profile_id,
        revenue_stream_id,
        to_char(revenue_date, 'YYYY-MM') as revenue_date
    from base
    where
        revenue_date < to_char(current_timestamp(), 'YYYY-MM-01')
        and profile_id is not null
),

fake_accounts_definition as ( -- fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
    select
        profile_id,
        count(distinct to_char(revenue_date, 'YYYY-MM')) unique_revenue_months,
        sum(revenue_in_usd)
    from base
        left join {{ ref('dim_client') }} cl
            on cl.client_id = base.profile_id
            and cl.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
        left join {{ ref('dim_contractor') }} cn
            on cn.contractor_id = base.profile_id
            and cn.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
    where
        (cl.client_id is not null or cn.contractor_id is not null)
    group by 1
    having
        sum(revenue_in_usd) < 10
        and count(distinct to_char(revenue_date, 'YYYY-MM')) = 1
)

select
    b.revenue_id,
    b.ref_id,
    b.invoice_id,
    b.revenue_stream_id,
    b.profile_id,
    case
        when fad.profile_id is not null then 1
        else 0
    end is_fake_account,
    b.team_id,
    b.organization_id,
    b.is_new_company,
    case
        when b.is_new_company = true then 'New activity'
        when pa.profile_id is not null then 'Returning revenue'
        else 'Upsell'
    end as revenue_activity_type,
    case is_new_company
        when true then 'New company'
        when false and pa.profile_id is not null then 'Existing company - returning revenue'
        when false and pa.profile_id is null then 'Existing company - upsell'
    end company_description,
    b.revenue_date,
    b.revenue_in_usd
from
    base b
    left join last_profile_activity pa
        on pa.profile_id = b.profile_id
        and pa.revenue_stream_id = b.revenue_stream_id
        and pa.revenue_date = to_char(b.revenue_date - interval '1 month', 'YYYY-MM')
    left join fake_accounts_definition fad
        on fad.profile_id = b.profile_id