-- alert_cs_rippling_war_room.sql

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
        gsi.region_revops,
        gsi.hris as hris_provider,
        gsi.contractor_eor_provider,
        gsi.global_payroll,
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
)

select *
from opportunities
