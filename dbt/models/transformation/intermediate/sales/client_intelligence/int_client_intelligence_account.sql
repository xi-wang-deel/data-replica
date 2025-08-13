-- int_client_intelligence_account.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce'],
) }}

with accounts_enriched as (
    select * from {{ ref('int_account_enriched') }}
),

account_team_members as (
    select * from {{ ref('stg_salesforce_deel__account_team_members') }}
),

activities as (
    select * from {{ ref('int_salesforce_activities') }}
    where completed_at::date <= current_date
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

users as (
    select * from {{ ref('int_salesforce_users') }}
),

balance_transactions as (
    select * from {{ ref('stg_deel_public__fee_balance_transactions') }}
),

prepaid_billing_periods as (
    select * from {{ ref('stg_deel_public__prepaid_billing_periods') }}
),

prepaid_billing_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

csm_segment as (
    select * from {{ ref('int_csm_segment') }}
),

golden_deel as (
    select *
    from {{ ref('int_golden_deel') }}
),

gong_conversation_contexts as (
    select *
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }}
),

gong_calls as (
    select *
    from {{ ref('stg_gong_data_cloud__calls') }}
),

gong_conversation_participants as (
    select * from {{ ref('stg_gong_data_cloud__conversation_participants') }}
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

escalations_organization_monthly as (
    select * from {{ ref('int_escalations_organization_monthly') }}
),

zendesk_tickets as (
    select * from {{ ref('int_zendesk_support_deel__tickets') }}
),

gainsight_activities as (
    select * from {{ ref('int_gainsight_activity_timeline') }}
),

balance_transactions_by_organization as (
    select
        organization_id,
        sum(amount) as pbc_balance_usd
    from balance_transactions
    where canceled_at is null
    group by 1
),

pb_invoices as (
    select
        cc.organization_id,
        sum(iff(fi.status = 'pending' and fi.due_date < current_date, fi.amount_usd, 0)) as overdue_amount_usd,
        sum(iff(fi.status = 'pending' and fi.due_date >= current_date, fi.amount_usd, 0)) as pending_not_overdue_usd
    from prepaid_billing_contracts as cc
        left join prepaid_billing_periods as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id
        left join invoices as fi
            on bp.invoice_id = fi.invoice_id
    group by 1
),

renewal_status as ( -- TODO: Figure out how to define this to filter on Won / Undecided opps instead of Closed Won / Open
    select
        account_id,
        sum(case when stage_name = 'Closed Won' then 1 else 0 end) as won_renewals,
        sum(case when stage_name not in ('Closed Won', 'Closed Lost', 'Unqualified', 'Pre-Qualification') then 1 else 0 end) as open_renewals,
        case
            when open_renewals > 0 then 'Open Renewal'
            when won_renewals > 0 then 'Won Renewal'
            else 'No Renewal'
        end as renewal_status
    from opportunities
    where opportunity_type in ('Sales Led Renewal', 'Auto-Renewal')
    group by 1
),

conversation_participants as (
    select
        conversation_key,
        listagg(participant_name, ', ') as participants
    from gong_conversation_participants
    where participant_type = 'attendee'
    group by 1
),

last_call_info as (
    select
        cc.object_id as account_id,
        concat('https://us-16794.app.gong.io/call?id=', call.conversation_id) as last_gong_call_link,
        call.call_start_date as last_gong_call_start_date,
        cp.participants as last_gong_call_participants,
        call.call_spotlight_brief as last_gong_call_spotlight_brief,
        call.call_spotlight_next_steps as last_gong_call_spotlight_next_steps
    from gong_conversation_contexts as cc
        left join gong_calls as call
            on cc.conversation_key = call.conversation_key
        left join conversation_participants as cp
            on call.conversation_key = cp.conversation_key
    where
        cc.object_type = 'account'
        and call.status = 'COMPLETED'
    qualify row_number() over (partition by cc.object_id order by call.call_start_date desc) = 1
),

last_activities as (
    select
        a.account_id,
        max_by(case when u.sales_role = 'GWC SDR' then a.activity_id end, a.activity_date) as last_activity_id_gwc_sdr,
        max_by(case when u.sales_role = 'AE' then a.activity_id end, a.activity_date) as last_activity_id_ae,
        max_by(case when u.sales_role = 'GWC' then a.activity_id end, a.activity_date) as last_activity_id_gwc,
        max_by(case when u.sales_role = 'SDR' then a.activity_id end, a.activity_date) as last_activity_id_sdr
    from activities as a
        left join users as u
            on a.activity_owner_id = u.user_id
    where
        a.activity_type is not null
        and a.activity_type != 'Other'
    group by 1
),

access_chains as (
    select
        atm.account_id,
        array_union_agg(split(u.access_email_route, ' / '))::varchar as account_access_email_chain
    from account_team_members as atm
        left join users as u
            on atm.user_id = u.user_id
    group by 1
),

-- Extract dates where each account had revenue
account_last_revenue_date as (
    select
        r.account_id,
        max(r.revenue_date) as last_saas_revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1
),

escalations_by_organization as (
    select
        organization_id,
        sum(total_escalations) as total_escalations,
        sum(open_escalations) as open_escalations,
        sum(closed_escalations) as closed_escalations
    from escalations_organization_monthly
    group by 1
),

all_activities as (
    select
        date_trunc(week, completed_at) as completed_week,
        account_id,
        coalesce(activity_type, 'Other') as activity_type,
        coalesce(activity_owner_role, 'Other') as activity_owner_role,
        count(activity_id) as count_activities
    from activities
    where completed_at >= current_date - interval '7 weeks'
    group by all
),

weekly_activities as (
    select
        account_id,
        array_agg(object_construct(
            'type', activity_type,
            'role', activity_owner_role,
            'week', completed_week,
            'activities', to_number(count_activities, 38, 2)
        )) as activities_json
    from all_activities
    group by 1
),

zendesk_tickets_by_organization as (
    select
        zdk.ticket_linked_organization_id as organization_id,
        count(zdk.ticket_id) as total_zendesk_tickets_opened,
        max(zdk.created_at::date) as last_zendesk_ticket_created_at,
        max(case when u.name = 'csm urgent assist' then zdk.created_at::date end) as last_scaled_pool_zendesk_ticket_created_at
    from zendesk_tickets as zdk
    left join {{ ref('int_salesforce_accounts_daily') }} as sad
        on 
            zdk.organization_id = sad.organization_id
            and zdk.created_at::date = sad.partition_date
    left join users as u
        on sad.account_csm_id = u.user_id
    group by 1
),

categorized_gainsight_activities as (
    select
        organization_id,
        activity_date,
        type_name,
        is_director_lead,
        is_manager_lead,
        is_csm_lead,
        case when type_name != 'Email' then 1 else 0 end as is_non_email,
        case when type_name = 'Meeting' then 1 else 0 end as is_meeting,
        case when type_name in ('Email', 'Slack/WhatsApp') then 1 else 0 end as is_low_engagement,
        case when type_name not in ('Email', 'Slack/WhatsApp') then 1 else 0 end as is_high_engagement,
        case when type_name in ('Meeting', 'Client Visit', 'Client Business Review', 'Call')
             then 1 else 0 end as is_high_touch_meeting
    from gainsight_activities
    where type_name in (
        'Meeting', 'Email', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit', 'Slack/WhatsApp'
    )
),

gainsight_activities_by_organization as (
    select
        organization_id,
        max(activity_date) as last_cs_activity_date,
        max(case when is_non_email = 1 then activity_date end) as last_non_email_cs_activity_date,
        max(case when is_meeting = 1 then activity_date end) as last_meeting_cs_activity_date,
        max(case when is_low_engagement = 1 then activity_date end) as last_low_engagement_cs_activity_date,
        max(case when is_high_engagement = 1 then activity_date end) as last_high_engagement_cs_activity_date,
        max(case when is_high_touch_meeting = 1 and is_director_lead then activity_date end) as last_cs_director_activity_date,
        max(case when is_high_touch_meeting = 1 and is_manager_lead then activity_date end) as last_cs_manager_activity_date,
        max(case when is_high_touch_meeting = 1 and is_csm_lead then activity_date end) as last_cs_csm_activity_date
    from categorized_gainsight_activities
    group by 1
),

organization_metrics as (
    select
        ae.account_id,
        btbo.pbc_balance_usd,
        pbi.overdue_amount_usd,
        pbi.pending_not_overdue_usd,
        ebo.total_escalations,
        ebo.open_escalations,
        ebo.closed_escalations,
        gd.is_golden_organization,
        gd.golden_threshold as golden_deel_threshold,
        gd.total_points as golden_deel_points,
        ae.annual_revenue_enriched,
        ae.year_founded_enriched,
        ae.total_funding_amount_enriched,
        ae.latest_funding_amount_enriched,
        ae.latest_funding_date_enriched,
        ae.number_of_locations_enriched,
        ae.latest_funding_round_enriched,
        ae.ownership_type_enriched,
        ae.employee_growth_1_year_enriched,
        ae.employee_growth_2_year_enriched,
        zdk.total_zendesk_tickets_opened,
        zdk.last_zendesk_ticket_created_at,
        zdk.last_scaled_pool_zendesk_ticket_created_at,
        gao.last_cs_activity_date,
        gao.last_non_email_cs_activity_date,
        gao.last_meeting_cs_activity_date,
        gao.last_low_engagement_cs_activity_date,
        gao.last_high_engagement_cs_activity_date,
        gao.last_cs_director_activity_date,
        gao.last_cs_manager_activity_date,
        gao.last_cs_csm_activity_date
    from accounts_enriched as ae
        left join balance_transactions_by_organization as btbo
            on ae.organization_id = btbo.organization_id
        left join pb_invoices as pbi
            on ae.organization_id = pbi.organization_id
        left join escalations_by_organization as ebo
            on ae.organization_id = ebo.organization_id
        left join golden_deel as gd
            on ae.organization_id = gd.organization_id
        left join zendesk_tickets_by_organization as zdk
            on ae.organization_id = zdk.organization_id
        left join gainsight_activities_by_organization as gao
            on ae.organization_id = gao.organization_id
),

final as (
    select
        -- IDs
        ae.account_id,
        ae.organization_id,
        ae.account_owner_id,
        ae.csm_id,
        ae.account_main_poc_contact_id,
        ae.bdr_account_owner_id,
        la.last_activity_id_gwc_sdr,
        la.last_activity_id_ae,
        la.last_activity_id_gwc,
        la.last_activity_id_sdr,

        -- Strings
        ae.account_name,
        ae.website,
        ae.linkedin_url,
        ae.industry_enriched as account_industry,
        ae.region_enriched,
        ae.sub_region_enriched,
        ae.hq_country_iso_2_enriched,
        ae.hq_country_name_enriched,
        ae.segment_enriched,
        ae.sub_segment_enriched,
        ae.hq_country_iso_2_enriched_source,
        ae.hq_country_iso_2_enriched_sources_list,
        ae.num_employees_enriched_source,
        ae.num_employees_sources_list,
        ac.account_access_email_chain,
        cs.csm_segment,
        case
            when alrd.account_id is null then 'prospect'
            when alrd.last_saas_revenue_date >= current_date - interval '180 days' then 'customer'
            else 'churned'
        end as account_type,
        ae.account_owner_name,
        ae.csm_name,
        rs.renewal_status,
        lci.last_gong_call_link,
        lci.last_gong_call_participants,
        lci.last_gong_call_spotlight_brief,
        lci.last_gong_call_spotlight_next_steps,
        ae.latest_funding_round_enriched,
        ae.ownership_type_enriched,

        -- Numerics
        ae.num_employees_enriched,
        om.pbc_balance_usd,
        om.overdue_amount_usd,
        om.pending_not_overdue_usd,
        om.total_escalations,
        om.open_escalations,
        om.closed_escalations,
        om.golden_deel_threshold,
        om.golden_deel_points,
        ae.annual_revenue_enriched,
        ae.year_founded_enriched,
        ae.total_funding_amount_enriched,
        ae.latest_funding_amount_enriched,
        ae.number_of_locations_enriched,
        ae.employee_growth_1_year_enriched,
        ae.employee_growth_2_year_enriched,
        om.total_zendesk_tickets_opened,

        -- Booleans
        coalesce(om.is_golden_organization, false) as is_golden_organization,

        -- Dates
        alrd.last_saas_revenue_date,
        lci.last_gong_call_start_date,
        ae.latest_funding_date_enriched,
        om.last_zendesk_ticket_created_at,
        om.last_scaled_pool_zendesk_ticket_created_at,
        om.last_cs_activity_date,
        om.last_meeting_cs_activity_date,
        om.last_non_email_cs_activity_date,
        om.last_low_engagement_cs_activity_date,
        om.last_high_engagement_cs_activity_date,
        om.last_cs_director_activity_date,
        om.last_cs_manager_activity_date,
        om.last_cs_csm_activity_date,

        -- Structured Objects
        wa.activities_json
    from
        accounts_enriched as ae
        left join last_activities as la
            on ae.account_id = la.account_id
        left join access_chains as ac
            on ae.account_id = ac.account_id
        left join csm_segment as cs
            on ae.account_id = cs.account_id
        left join account_last_revenue_date as alrd
            on ae.account_id = alrd.account_id
        left join weekly_activities as wa
            on ae.account_id = wa.account_id
        left join renewal_status as rs
            on ae.account_id = rs.account_id
        left join last_call_info as lci
            on ae.account_id = lci.account_id
        left join organization_metrics as om
            on ae.account_id = om.account_id
)

select * from final
