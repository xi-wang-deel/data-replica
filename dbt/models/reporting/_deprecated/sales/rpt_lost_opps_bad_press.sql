-- rpt_lost_opps_bad_press

{{ config(
    unique_key = 'opportunity_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ["daly"],
    enabled = false
) }}

/*
    This model was used to identify opportunities that were lost due to bad press.
    It is no longer used and is deprecated.
*/

with

events_keywords as (select * from {{ ref('rpt_bad_press_events') }}),

objs as (
    select
        link_to_type,
        link_to_id,
        -- array_agg(event_key) as event_keys,
        count(distinct iff(event_type = 'call', event_key, null)) as num_flagged_calls,
        count(distinct iff(event_type = 'email', event_key, null)) > 0 as has_flagged_email,
        min(event_date) as first_flagged_event_date,
        max(event_date) as last_flagged_event_date,
        array_sort(array_agg(distinct pr_event)) as pr_events,
        array_sort(array_distinct(array_union_agg(keywords))) as keywords
    from events_keywords
    group by all
)
-- select * from objs;
,
opps as (
    select
        ob.link_to_type,
        so.account_id,
        ob.link_to_id as opportunity_id,
        so.opportunity_name,
        so.opportunity_close_date,
        round(so.amount, 2) as opportunity_amount,
        round(so.expected_mrr * 12, 2) as opportunity_arr,
        su.email as opportunity_owner_email,
        ob.num_flagged_calls,
        ob.has_flagged_email,
        ob.last_flagged_event_date,
        array_to_string(ob.pr_events, ', ') as pr_events,
        array_to_string(ob.keywords, ', ') as keyworks
        -- ob.event_keys
    from objs as ob
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__opportunities as so
            on ob.link_to_id = so.opportunity_id
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__users as su
            on so.opportunity_owner_id = su.user_id
    where
        ob.link_to_type = 'opportunity'
        and so.stage_name = 'Closed Lost'
)
-- select * from opps;
,
account_opps as (
    select
        ob.link_to_type,
        so.account_id,
        so.opportunity_id,
        so.opportunity_name,
        so.opportunity_close_date,
        round(so.amount, 2) as opportunity_amount,
        round(so.expected_mrr * 12, 2) as opportunity_arr,
        su.email as opportunity_owner_email,
        ob.num_flagged_calls,
        ob.has_flagged_email,
        ob.last_flagged_event_date,
        array_to_string(ob.pr_events, ', ') as pr_events,
        array_to_string(ob.keywords, ', ') as keyworks
        -- ob.event_keys
    from objs as ob
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__opportunities as so
            on
                ob.link_to_id = so.account_id
                and ob.first_flagged_event_date <= so.opportunity_close_date
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__users as su
            on so.opportunity_owner_id = su.user_id
    where
        ob.link_to_type = 'account'
        and so.stage_name = 'Closed Lost'
)
-- select * from account_opps;
,
contact_opps as (
    select
        ob.link_to_type,
        so.account_id,
        so.opportunity_id,
        so.opportunity_name,
        so.opportunity_close_date,
        round(so.amount, 2) as opportunity_amount,
        round(so.expected_mrr * 12, 2) as opportunity_arr,
        su.email as opportunity_owner_email,
        ob.num_flagged_calls,
        ob.has_flagged_email,
        ob.last_flagged_event_date,
        array_to_string(ob.pr_events, ', ') as pr_events,
        array_to_string(ob.keywords, ', ') as keyworks
        -- ob.event_keys
    from objs as ob
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__opportunities as so
            on
                ob.link_to_id = so.opportunity_main_contact_id
                and ob.first_flagged_event_date <= so.opportunity_close_date
        left join transformation.stg_salesforce_deel.stg_salesforce_deel__users as su
            on so.opportunity_owner_id = su.user_id
    where
        ob.link_to_type = 'contact'
        and so.stage_name = 'Closed Lost'
)
-- select * from contact_opps;
,
final as (
    select * from opps

    union all

    select * from account_opps
    where opportunity_id not in (select distinct opportunity_id from opps)

    union all

    select * from contact_opps
    where
        opportunity_id not in (select distinct opportunity_id from opps)
        and opportunity_id not in (select distinct opportunity_id from account_opps)
)

select * from final
