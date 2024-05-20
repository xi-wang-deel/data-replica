-- int_legalpad_sales_conversions_base.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    tags = ['legalpad'],
    enabled = false
  )
}}


with leads_created_by_month as (
    select
        date_trunc("month", created_date) as month,
        case
            when lead_source in {{ var("general_lead_source") }}
                then 'General'
            when lead_source in ('Event / Webinar', 'Event', 'Webinar') then 'Event / Webinar'
            else lead_source
        end as channel_category,
        count(*) as num_leads_created
    from
        {{ ref("stg_salesforce_legalpad__lead") }}
    group by month, channel_category
),

opps_created_by_month as (
    select
        date_trunc("month", created_date) as month,
        case
            when lead_source in {{ var("general_lead_source") }}
                then 'General'
            when lead_source in ('Event / Webinar', 'Event', 'Webinar') then 'Event / Webinar'
            else lead_source
        end as channel_category,
        count(*) as num_opps_created
    from
        {{ ref("stg_salesforce_legalpad__opportunity") }}
    group by month, channel_category
),

opps_booked_by_month as (
    select
        date_trunc("month", mr_entered_stage_date_booked) as month,
        case
            when lead_source in {{ var("general_lead_source") }}
                then 'General'
            when lead_source in ('Event / Webinar', 'Event', 'Webinar') then 'Event / Webinar'
            else lead_source
        end as channel_category,
        count(*) as num_opps_booked
    from
        {{ ref("stg_salesforce_legalpad__opportunity") }}
    group by month, channel_category
),

final as (
    select distinct
        l.month,
        l.channel_category,
        coalesce(l.num_leads_created,0) as num_leads_created,
        coalesce(oc.num_opps_created,0) as num_opps_created,
        coalesce(ob.num_opps_booked,0) as num_opps_booked
    from
        leads_created_by_month as l
        left join opps_created_by_month as oc
            on oc.month = l.month and oc.channel_category = l.channel_category
        left join opps_booked_by_month as ob
            on ob.month = l.month and ob.channel_category = l.channel_category
)

select *
from final
order by month desc
