-- alert_cs_bamboo_war_room_msg.sql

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
        organization_name,
        organization_id,
        hris,
        region_rev_ops,
        csm_manager,
        status,
        contractor_eor_provider
    from {{ ref('stg_gainsight_deel__company') }}
    where hris in ('bamboohr', 'Bamboo')
        and region_rev_ops is not null
        and status = 'Active'
),

order_form as (
    select
        organization_id,
        has_active_order_form as has_order_form
    from {{ ref('dim_organization') }}
),

engagement as (
    select
        organization_id,
        date_trunc('month', reporting_date) as reporting_month,
        max(client_engagement_status) as client_engagement_status,
    from {{ ref('cs_engagement') }}
    where date_trunc('month', reporting_date) = date_trunc('month', current_date)
    group by 1, 2
),

opportunities as (
    select
        gsi.organization_name,
        gsi.organization_id,
        gso.csm_client_segment,
        gsi.region_rev_ops,
        gsi.hris as hris_provider,
        gsi.contractor_eor_provider,
        gso.csm_name,
        gso.total_arr,
        gso.total_arr_saas,
        e.client_engagement_status as engagement_curve,
        gso.last_month_revenue_saas,
        gso.count_contracts_active_eor,
        coalesce(orf.has_order_form, false) as has_active_order_form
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
        sum(case when region_rev_ops = 'EMEA' then 1 end) as total_emea_opportunities,
        sum(case when region_rev_ops != 'EMEA' then 1 end) as total_apac_nam_opportunities,
        -- closed won opportunities
        sum(case when has_active_order_form then 1 end) as total_closed_won_opportunities,
        sum(case when has_active_order_form and region_rev_ops = 'EMEA' then 1 end) as total_emea_closed_won_opportunities,
        sum(case when has_active_order_form and region_rev_ops != 'EMEA' then 1 end) as total_apac_nam_closed_won_opportunities,
        -- percentages
        total_closed_won_opportunities/total_emea_opportunities * 100 as per_closed_won_opportunities,
        to_char(round(per_closed_won_opportunities, 1), 'FM999.0') || '%' as per_closed_won_opportunities_formatted,
        to_char(round(25 - per_closed_won_opportunities, 1), 'FM999.0') || '%' as gap_to_target
    from opportunities
)

select
    concat(
        '*Automation*:',
        '\n\n',
        'W/C ', dateadd(day, -5, current_date),'- Weekly Bamboo War Room Update',
        '\n\n',
        '*EMEA Focus opportunities*:', coalesce(cast(total_emea_opportunities as text), 'N/A'),
        '\n',
        '`Closed Won:` ', coalesce(cast(total_emea_closed_won_opportunities as text), 'N/A'),
        '\n\n',
        '*NAM & APAC Focus opportunities*:', coalesce(cast(total_apac_nam_opportunities as text), 'N/A'),
        '\n',
        '`Closed Won:` ', coalesce(cast(total_apac_nam_closed_won_opportunities as text), 'N/A'),
        '\n\n',
        '*Overall progress toward our 25% Closed Won goal by EOQ*:',
        '\n',
        coalesce(cast(total_closed_won_opportunities as text), 'N/A'),' of ', coalesce(cast(total_emea_opportunities as text), 'N/A'), ' → '
        , coalesce(cast(per_closed_won_opportunities_formatted as text), 'N/A'), '\n',
        coalesce(cast(gap_to_target as text), 'N/A'),' gap to target',
        '\n\n',
        'cc: <@U0877AC6718>, <@S06GDRF5W83>'
    ) as slack_message
from opportunities_enriched
