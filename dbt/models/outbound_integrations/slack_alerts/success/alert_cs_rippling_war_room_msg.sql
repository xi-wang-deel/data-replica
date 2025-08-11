-- alert_cs_rippling_war_room_msg.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with gs_outbound_orgs as (
    select
        organization_id,
        csm_segment as csm_client_segment,
        csm_name,
        total_arr_saas,
        total_arr,
        count_contracts_active_eor,
        last_month_revenue_saas
    from {{ ref('gainsight_organizations') }}
),

gs_inbound_orgs as (
    select
        c.organization_name,
        c.organization_id,
        c.hris,
        coalesce(c.region_rev_ops, iae.region_enriched) as region_revops,
        c.csm_manager,
        c.status,
        c.contractor_eor_provider,
        c.global_payroll
    from {{ ref('stg_gainsight_deel__company') }} as c
        left join {{ ref('int_account_enriched') }} as iae
            on c.organization_id = iae.organization_id
    where
        (c.hris = 'Rippling' or c.contractor_eor_provider = 'Rippling' or c.global_payroll = 'Rippling' or c.domestic_payroll in ('Rippling Payroll', 'Rippling PEO', 'Rippling'))
        and region_revops is not null
        and c.status = 'Active'
),

order_form as (
    select
        organization_id,
        case when last_order_form_signed_date between current_date() - interval '7 day' and current_date() then true end as had_of_signed_last_week,
        case when last_order_form_signed_date >= '2025-06-01' then true end as had_of_signed_since_initiative
    from {{ ref('dim_organization') }}
),

engagement as (
    select
        organization_id,
        date_trunc('month', reporting_date) as reporting_month,
        max(client_engagement_status) as client_engagement_status
    from {{ ref('cs_engagement') }}
    where date_trunc('month', reporting_date) = date_trunc('month', current_date)
    group by 1, 2
),

opportunities as (
    select
        gsi.organization_name,
        gsi.organization_id,
        gso.csm_client_segment,
        case when gsi.region_revops = 'NAM' then 'AMS' else gsi.region_revops end as region_revops,
        gsi.hris as hris_provider,
        gsi.contractor_eor_provider,
        gso.csm_name,
        gso.total_arr,
        gso.total_arr_saas,
        e.client_engagement_status as engagement_curve,
        gso.last_month_revenue_saas,
        gso.count_contracts_active_eor,
        coalesce(orf.had_of_signed_last_week, false) as had_order_form_signed_last_week,
        coalesce(orf.had_of_signed_since_initiative, false) as had_order_form_signed_since_initiative
    from gs_inbound_orgs as gsi
        left join gs_outbound_orgs as gso
            on gsi.organization_id = gso.organization_id
        left join order_form as orf
            on gsi.organization_id = orf.organization_id
        left join engagement as e
            on gso.organization_id = e.organization_id
),

opportunities_enriched as (
    select
        -- total opportunities
        count(*) as total_opportunities,
        sum(case when region_revops = 'EMEA' then 1 end) as total_emea_opportunities,
        sum(case when region_revops = 'AMS' then 1 end) as total_nam_opportunities,
        sum(case when region_revops = 'APAC' then 1 end) as total_apac_opportunities,
        -- closed won opportunities this week
        sum(case when had_order_form_signed_last_week then 1 end) as tw_closed_won_opportunities,
        sum(case when had_order_form_signed_last_week and region_revops = 'EMEA' then 1 end) as tw_emea_closed_won_opportunities,
        sum(case when had_order_form_signed_last_week and region_revops = 'AMS' then 1 end) as tw_nam_closed_won_opportunities,
        sum(case when had_order_form_signed_last_week and region_revops = 'APAC' then 1 end) as tw_apac_closed_won_opportunities,
        -- closed won opportunities since start of initiative
        sum(case when had_order_form_signed_since_initiative then 1 end) as total_closed_won_opportunities,
        sum(case when had_order_form_signed_since_initiative and region_revops = 'EMEA' then 1 end) as total_emea_closed_won_opportunities,
        sum(case when had_order_form_signed_since_initiative and region_revops = 'AMS' then 1 end) as total_nam_closed_won_opportunities,
        sum(case when had_order_form_signed_since_initiative and region_revops = 'APAC' then 1 end) as total_apac_closed_won_opportunities,
        -- percentages
        total_closed_won_opportunities / total_opportunities * 100 as per_closed_won_opportunities,
        to_char(round(per_closed_won_opportunities, 1), 'FM999.0') || '%' as per_closed_won_opportunities_formatted,
        case
            when per_closed_won_opportunities < 15
                then
                    to_char(round(15 - per_closed_won_opportunities, 1), 'FM999.0') || '% gap to target'
            else
                '+' || to_char(round(per_closed_won_opportunities - 15, 1), 'FM999.0') || '% above target'
        end as gap_to_target
    from opportunities
)

select
    concat(
        '*Automation*:',
        '\n\n',
        'W/C ', dateadd(day, -5, current_date), '- Weekly Rippling War Room Update',
        '\n\n',
        '*EMEA Focus opportunities*: ', coalesce(cast(total_emea_opportunities as text), '0'),
        '\n\n',
        '`Closed Won this week:` ', coalesce(cast(tw_emea_closed_won_opportunities as text), '0'),
        '\n\n',
        '`Closed Won since the beginning of the quarter:` ', coalesce(cast(total_emea_closed_won_opportunities as text), '0'),
        '\n\n',
        '*NAM/AMS Focus opportunities*: ', coalesce(cast(total_nam_opportunities as text), '0'),
        '\n\n',
        '`Closed Won this week:` ', coalesce(cast(tw_nam_closed_won_opportunities as text), '0'),
        '\n\n',
        '`Closed Won since the beginning of the quarter:` ', coalesce(cast(total_nam_closed_won_opportunities as text), '0'),
        '\n\n',
        '*APAC Focus opportunities*: ', coalesce(cast(total_apac_opportunities as text), '0'),
        '\n\n',
        '`Closed Won this week:` ', coalesce(cast(tw_apac_closed_won_opportunities as text), '0'),
        '\n\n',
        '`Closed Won since the beginning of the quarter:` ', coalesce(cast(total_apac_closed_won_opportunities as text), '0'),
        '\n\n',
        '*Overall progress toward our 15% Closed Won goal by EOQ*:',
        '\n\n',
        '`Closed Won since the beginning of the quarter:` ', coalesce(cast(total_closed_won_opportunities as text), '0'),
        '\n\n',
        coalesce(cast(total_closed_won_opportunities as text), '0'), ' of ', coalesce(cast(total_opportunities as text), '0'), ' → ',
        coalesce(cast(per_closed_won_opportunities_formatted as text), '0'), '\n',
        coalesce(cast(gap_to_target as text), '0'),
        '\n\n',
        'cc: <@U0877AC6718>, <@U093JV79VPG>, <!subteam^S06GDRF5W83|csm-leads>'
    ) as slack_message
from opportunities_enriched
